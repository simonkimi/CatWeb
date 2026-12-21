mod autocomplete_parser;
pub use autocomplete_parser::autocomplete_parser_with_dictionary;
mod components;
mod context;
mod document_context;
mod fetch;
mod gallery_parser;
mod header_rules;
mod html_parser;
pub(crate) mod image_transform;
mod json_context;
mod list_parser;
mod mixed_context;
mod network_processor;
mod page_script;
mod page_tools;
pub(crate) fn install_rule_tools(ctx:&mut boa_engine::Context)->boa_engine::JsResult<()>{
    page_tools::install_crypto(ctx)?;
    processor_tools::install(ctx)
}
mod post_process;
mod processor_tools;
mod reader_parser;
mod script;
mod variables;

use std::cell::Cell;

thread_local! {
    static TRACE_LABEL: Cell<Option<&'static str>> = const { Cell::new(None) };
}

pub(crate) fn set_trace(label: Option<&'static str>) {
    TRACE_LABEL.set(label);
}

pub(super) fn trace_label() -> Option<&'static str> {
    TRACE_LABEL.with(Cell::get)
}
#[cfg(test)]
mod fetch_tests;
#[cfg(test)]
mod page_tools_tests;
#[cfg(test)]
mod script_tests;

#[cfg(test)]
pub use gallery_parser::gallery_parser;
#[cfg(test)]
pub use gallery_parser::gallery_parser_with_runtime;
pub use html_parser::html_parser;
#[cfg(test)]
pub use list_parser::list_parser;
#[cfg(test)]
pub use list_parser::list_parser_with_runtime;
#[cfg(test)]
pub use reader_parser::reader_parser;
#[cfg(test)]
pub use reader_parser::reader_parser_with_runtime;

pub use gallery_parser::gallery_parser_with_dictionary;
pub use list_parser::list_parser_with_dictionary;
pub use page_script::run_page_script;
pub use reader_parser::reader_parser_with_dictionary;

#[cfg(test)]
mod dictionary_tests;

#[cfg(test)]
pub use autocomplete_parser::{autocomplete_parser, autocomplete_parser_with_runtime};

#[cfg(test)]
mod json_parser_tests;

#[cfg(test)]
mod format_tests;

#[cfg(test)]
mod variable_tests;

pub use network_processor::{
    run_page_script_with_processors, run_request_processor, run_response_processor,
};

#[cfg(test)]
mod network_processor_tests;
