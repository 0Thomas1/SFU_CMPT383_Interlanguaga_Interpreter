use std::os::raw::{c_int};
mod language;
mod helpers;
use crate::language::*;
use crate::helpers::*;

#[no_mangle]
pub extern "C" fn int_val_c(v: *mut Value) -> c_int {
    unsafe {
        return int_val(v);
    }
}

