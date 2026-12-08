//! What this thread is doing now, for a crash report: set before a call
//! into a host library that may crash (the driver compiling a pipeline),
//! read by the exception handler on the faulting thread.

use std::cell::RefCell;

thread_local! {
    static NOW: RefCell<String> = const { RefCell::new(String::new()) };
}

/// Notes what this thread is doing now (empty: nothing to say).
pub fn set(what: String) {
    NOW.with(|n| {
        if let Ok(mut n) = n.try_borrow_mut() {
            *n = what;
        }
    });
}

/// What this thread noted last ([`set`]), empty when nothing.
pub fn get() -> String {
    NOW.try_with(|n| n.try_borrow().map(|n| n.clone()).unwrap_or_default()).unwrap_or_default()
}
