mod defaults;
mod model;
mod ui;
mod window_ctrl;

use rust_glass::prelude::*;
use ui::ScindoSettingsApp;

fn main() -> Result<(), String> {
    let options = Options {
        title: "Scindo Preferences".into(),
        size: (740.0, 660.0),
        min_size: (620.0, 500.0),
        ..Default::default()
    };

    run(options, ScindoSettingsApp::default())
}
