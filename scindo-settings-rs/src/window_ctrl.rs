use rust_glass::winit::raw_window_handle::{HasWindowHandle, RawWindowHandle};
use std::ffi::c_void;

#[link(name = "objc", kind = "dylib")]
extern "C" {
    fn objc_getClass(name: *const std::ffi::c_char) -> *mut c_void;
    fn sel_registerName(name: *const std::ffi::c_char) -> *mut c_void;
    fn objc_msgSend();
}

unsafe fn send0(obj: *mut c_void, sel_name: &[u8]) -> *mut c_void {
    let sel = sel_registerName(sel_name.as_ptr().cast());
    let f: unsafe extern "C" fn(*mut c_void, *mut c_void) -> *mut c_void =
        std::mem::transmute(objc_msgSend as *const ());
    f(obj, sel)
}

unsafe fn send1_void(obj: *mut c_void, sel_name: &[u8], arg: *mut c_void) {
    let sel = sel_registerName(sel_name.as_ptr().cast());
    let f: unsafe extern "C" fn(*mut c_void, *mut c_void, *mut c_void) =
        std::mem::transmute(objc_msgSend as *const ());
    f(obj, sel, arg);
}

unsafe fn send1_ptr_ret(obj: *mut c_void, sel_name: &[u8], arg: *const std::ffi::c_char) -> *mut c_void {
    let sel = sel_registerName(sel_name.as_ptr().cast());
    let f: unsafe extern "C" fn(*mut c_void, *mut c_void, *const std::ffi::c_char) -> *mut c_void =
        std::mem::transmute(objc_msgSend as *const ());
    f(obj, sel, arg)
}

unsafe fn send1_bool(obj: *mut c_void, sel_name: &[u8], arg: i8) {
    let sel = sel_registerName(sel_name.as_ptr().cast());
    let f: unsafe extern "C" fn(*mut c_void, *mut c_void, i8) =
        std::mem::transmute(objc_msgSend as *const ());
    f(obj, sel, arg);
}

unsafe fn send1_f64(obj: *mut c_void, sel_name: &[u8], arg: f64) {
    let sel = sel_registerName(sel_name.as_ptr().cast());
    let f: unsafe extern "C" fn(*mut c_void, *mut c_void, f64) =
        std::mem::transmute(objc_msgSend as *const ());
    f(obj, sel, arg);
}

unsafe fn shared_app_and_window() -> (*mut c_void, *mut c_void) {
    let cls = objc_getClass(b"NSApplication\0".as_ptr().cast());
    if cls.is_null() {
        return (std::ptr::null_mut(), std::ptr::null_mut());
    }
    let app = send0(cls, b"sharedApplication\0");
    if app.is_null() {
        return (std::ptr::null_mut(), std::ptr::null_mut());
    }
    let mut win = send0(app, b"keyWindow\0");
    if win.is_null() {
        win = send0(app, b"mainWindow\0");
    }
    (app, win)
}

/// Configures a borderless macOS window with large continuous rounded corners (32pt),
/// transparent background around the corners, and native window drop shadow.
pub fn configure_seamless_window(window: &rust_glass::winit::window::Window) {
    window.set_decorations(false);

    let Ok(handle) = window.window_handle() else {
        return;
    };
    let RawWindowHandle::AppKit(appkit) = handle.as_raw() else {
        return;
    };

    unsafe {
        let ns_view = appkit.ns_view.as_ptr();
        if ns_view.is_null() {
            return;
        }
        let win = send0(ns_view, b"window\0");
        if win.is_null() {
            return;
        }

        send1_bool(win, b"setOpaque:\0", 0);
        let ns_color_cls = objc_getClass(b"NSColor\0".as_ptr().cast());
        if !ns_color_cls.is_null() {
            let clear_color = send0(ns_color_cls, b"clearColor\0");
            if !clear_color.is_null() {
                send1_void(win, b"setBackgroundColor:\0", clear_color);
            }
        }
        send1_bool(win, b"setHasShadow:\0", 1);
        send1_bool(win, b"setMovableByWindowBackground:\0", 0);

        send1_bool(ns_view, b"setWantsLayer:\0", 1);
        let layer = send0(ns_view, b"layer\0");
        if !layer.is_null() {
            send1_f64(layer, b"setCornerRadius:\0", 32.0);
            send1_bool(layer, b"setMasksToBounds:\0", 1);

            let ns_str_cls = objc_getClass(b"NSString\0".as_ptr().cast());
            if !ns_str_cls.is_null() {
                let continuous = send1_ptr_ret(
                    ns_str_cls,
                    b"stringWithUTF8String:\0",
                    b"continuous\0".as_ptr().cast(),
                );
                if !continuous.is_null() {
                    send1_void(layer, b"setCornerCurve:\0", continuous);
                }
            }
        }

        let _ = send0(win, b"invalidateShadow\0");
    }
}

pub fn minimize_window() {
    unsafe {
        let (_, win) = shared_app_and_window();
        if !win.is_null() {
            send1_void(win, b"miniaturize:\0", std::ptr::null_mut());
        }
    }
}

pub fn zoom_window() {
    unsafe {
        let (_, win) = shared_app_and_window();
        if !win.is_null() {
            send1_void(win, b"zoom:\0", std::ptr::null_mut());
        }
    }
}

pub fn close_window() {
    std::process::exit(0);
}

pub fn start_window_drag() {
    unsafe {
        let (app, win) = shared_app_and_window();
        if app.is_null() || win.is_null() {
            return;
        }
        let event = send0(app, b"currentEvent\0");
        if !event.is_null() {
            send1_void(win, b"performWindowDragWithEvent:\0", event);
        }
    }
}
