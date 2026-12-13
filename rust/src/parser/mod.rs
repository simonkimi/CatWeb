mod autocomplete_parser;
mod components;
mod context;
mod document_context;
mod fetch;
mod gallery_parser;
mod header_rules;
mod html_parser;
mod json_context;
mod list_parser;
mod network_processor;
mod page_script;
mod page_tools;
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

pub use gallery_parser::gallery_parser;
pub use gallery_parser::gallery_parser_with_runtime;
pub use html_parser::html_parser;
pub use list_parser::list_parser;
pub use list_parser::list_parser_with_runtime;
pub use reader_parser::reader_parser;
pub use reader_parser::reader_parser_with_runtime;

pub use gallery_parser::gallery_parser_with_dictionary;
pub use list_parser::list_parser_with_dictionary;
pub use page_script::run_page_script;
pub use reader_parser::reader_parser_with_dictionary;

#[cfg(test)]
mod dictionary_tests;

pub use autocomplete_parser::{
    autocomplete_parser, autocomplete_parser_with_dictionary, autocomplete_parser_with_runtime,
};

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
