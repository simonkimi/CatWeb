mod components;
mod context;
mod fetch;
mod gallery_parser;
mod html_parser;
mod list_parser;
mod reader_parser;
mod script;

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
mod script_tests;

pub use gallery_parser::gallery_parser;
pub use gallery_parser::gallery_parser_with_runtime;
pub use html_parser::html_parser;
pub use list_parser::list_parser;
pub use list_parser::list_parser_with_runtime;
pub use reader_parser::reader_parser;
pub use reader_parser::reader_parser_with_runtime;

pub use gallery_parser::gallery_parser_with_dictionary;
pub use gallery_parser::gallery_parser_with_fetch;
pub use list_parser::list_parser_with_dictionary;
pub use list_parser::list_parser_with_fetch;
pub use reader_parser::reader_parser_with_dictionary;
pub use reader_parser::reader_parser_with_fetch;

#[cfg(test)]
mod dictionary_tests;
