use std::{cell::RefCell, rc::Rc, sync::Arc};

use boa_engine::{
    Context, JsError, JsNativeError, JsResult, JsValue, NativeFunction, Script, Source, js_string,
};
use xmloxide::html5::parse_html5;

use crate::api::dictionary::Dictionary;
use crate::errors::{PARSER_ERROR, ParseError};
use crate::models::runtime::{
    PageScriptOutput, ParserEnvironmentPatch, ParserFetchContext, ParserRuntimeContext,
};

use super::fetch::{self, FetchState};
use super::script::{
    FieldVariables, Host, node, node_ref, query_css, query_xpath, search_dictionary, string_arg,
    type_error, variables_object,
};

pub(super) struct PageFetch {
    pub(super) state: Rc<RefCell<FetchState>>,
}

pub fn run_page_script(
    source: &str,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    fetch: ParserFetchContext,
) -> Result<PageScriptOutput, ParseError> {
    let mut context = create_context(runtime, dictionary, &fetch)?;
    finish_page(&mut context, source)
}

pub(super) fn create_context(
    mut runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    fetch: &ParserFetchContext,
) -> Result<Context, ParseError> {
    validate_runtime(&runtime)?;
    runtime.normalize();
    let dark = runtime.dark;
    let mut context = Context::default();
    install(&mut context).map_err(script_error)?;
    let variables = Rc::new(RefCell::new(FieldVariables {
        runtime,
        results: super::variables::ResultValues::default(),
        patch: ParserEnvironmentPatch::default(),
        display_set: false,
        display_value: None,
        result_set: false,
        result: String::new(),
        diagnostics: Vec::new(),
    }));
    context.insert_data(Host {
        variables,
        dictionary,
        dark,
    });
    context.insert_data(PageFetch {
        state: Rc::new(RefCell::new(FetchState::new(fetch))),
    });
    Ok(context)
}

pub(super) fn finish_page(
    context: &mut Context,
    source: &str,
) -> Result<PageScriptOutput, ParseError> {
    let value = call(context, source).map_err(script_error)?;
    let Some(json) = value.to_json(context).map_err(script_error)? else {
        return Err(script_error("page script must return an object"));
    };
    if !json.is_object() {
        return Err(script_error("page script must return an object"));
    }
    Ok(PageScriptOutput {
        json: serde_json::to_string(&json).map_err(script_error)?,
        environment: context
            .get_data::<Host>()
            .expect("script host installed")
            .variables
            .borrow()
            .patch
            .clone(),
    })
}

fn validate_runtime(runtime: &ParserRuntimeContext) -> Result<(), ParseError> {
    for (scope, values) in [
        ("global", &runtime.global),
        ("scope", &runtime.scope),
        ("local", &runtime.local),
        ("overrides", &runtime.overrides),
    ] {
        for (name, value) in values {
            if matches!(value, crate::models::runtime::ParserScalar::Number(number) if !number.is_finite())
            {
                return Err(ParseError::new(
                    PARSER_ERROR,
                    format!("runtime.{scope}.{name}: variables must contain finite numbers"),
                ));
            }
        }
    }
    Ok(())
}

fn install(context: &mut Context) -> JsResult<()> {
    super::page_tools::install(context)?;
    context.register_global_builtin_callable(
        js_string!("$css"),
        2,
        NativeFunction::from_fn_ptr(|_, args, ctx| {
            let (doc, id) = node_ref(args.first().unwrap_or(&JsValue::undefined()))?;
            query_css(doc, id, &string_arg(args, 1)?, ctx)
        }),
    )?;
    context.register_global_builtin_callable(
        js_string!("$xpath"),
        2,
        NativeFunction::from_fn_ptr(|_, args, ctx| {
            let (doc, id) = node_ref(args.first().unwrap_or(&JsValue::undefined()))?;
            query_xpath(doc, id, &string_arg(args, 1)?, ctx)
        }),
    )?;
    context.register_global_builtin_callable(
        js_string!("$isDark"),
        0,
        NativeFunction::from_fn_ptr(|_, _, ctx| {
            Ok(ctx
                .get_data::<Host>()
                .expect("script host installed")
                .dark
                .into())
        }),
    )?;
    context.register_global_builtin_callable(
        js_string!("$fetch"),
        1,
        NativeFunction::from_fn_ptr(|_, args, ctx| {
            let fetch = ctx
                .get_data::<PageFetch>()
                .expect("page fetch installed")
                .state
                .clone();
            fetch::invoke(&fetch, args, ctx)
        }),
    )?;
    context.register_global_builtin_callable(
        js_string!("$parseHtml"),
        1,
        NativeFunction::from_fn_ptr(parse_html),
    )?;
    Ok(())
}

fn parse_html(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    let html = string_arg(args, 0)?;
    let doc = parse_html5(&html).map_err(|error| owned_error(error.to_string()))?;
    let doc = Arc::new(doc);
    let root = doc
        .root_element()
        .ok_or_else(|| type_error("document has no root element"))?;
    Ok(node(doc, root, context))
}

pub(super) fn call(context: &mut Context, source: &str) -> JsResult<JsValue> {
    let wrapped = format!("(function() {{\n{source}\n}})");
    let script = Script::parse(Source::from_bytes(wrapped.as_bytes()), None, context)?;
    script.codeblock(context)?;
    let function = script
        .evaluate(context)?
        .as_object()
        .ok_or_else(|| type_error("compiled script is not a function"))?;
    let vars = variables_object(context);
    let dict = boa_engine::object::ObjectInitializer::new(context)
        .function(
            NativeFunction::from_fn_ptr(search_dictionary),
            js_string!("search"),
            2,
        )
        .build();
    let global = context.global_object();
    global.set(js_string!("$var"), vars, true, context)?;
    global.set(js_string!("$dict"), dict, true, context)?;
    function.call(&JsValue::undefined(), &[], context)
}

fn owned_error(message: String) -> JsError {
    JsNativeError::typ().with_message(message).into()
}

fn script_error(error: impl ToString) -> ParseError {
    ParseError::new(PARSER_ERROR, error.to_string())
}
