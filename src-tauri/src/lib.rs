use std::{env, path::PathBuf, process::Command};

use serde::Deserialize;

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct ParseOptions {
    file: String,
    format: String,
    ocr: bool,
    ocr_language: String,
    target_pages: String,
    password: String,
}

fn cargo_bin() -> Option<PathBuf> {
    env::var_os("CARGO_HOME")
        .map(PathBuf::from)
        .or_else(|| env::home_dir().map(|home| home.join(".cargo")))
        .map(|dir| dir.join("bin"))
}

/// Apps launched from Finder don't inherit the shell PATH, so add the usual
/// locations of cargo, cmake (needed to build liteparse) and its converters.
fn search_path() -> std::ffi::OsString {
    let current = env::var_os("PATH").unwrap_or_default();
    let dirs = cargo_bin()
        .into_iter()
        .chain(env::split_paths(&current))
        .chain(["/opt/homebrew/bin", "/usr/local/bin"].map(PathBuf::from));
    env::join_paths(dirs).unwrap_or(current)
}

fn program(name: &str) -> PathBuf {
    let file = format!("{name}{}", env::consts::EXE_SUFFIX);
    env::split_paths(&search_path())
        .map(|dir| dir.join(&file))
        .find(|path| path.is_file())
        .unwrap_or_else(|| PathBuf::from(file))
}

/// Runs a program off the UI thread and returns its stdout, or stderr on failure.
async fn run_program(name: &'static str, args: Vec<String>) -> Result<String, String> {
    tauri::async_runtime::spawn_blocking(move || {
        let mut command = Command::new(program(name));
        command.args(args).env("PATH", search_path());
        // Don't flash a console window for each command (CREATE_NO_WINDOW).
        #[cfg(windows)]
        std::os::windows::process::CommandExt::creation_flags(&mut command, 0x0800_0000);
        let output = command
            .output()
            .map_err(|e| format!("Could not run {name}: {e}"))?;
        if output.status.success() {
            Ok(String::from_utf8_lossy(&output.stdout).into_owned())
        } else {
            Err(String::from_utf8_lossy(&output.stderr).into_owned())
        }
    })
    .await
    .map_err(|e| e.to_string())?
}

fn parse_args(options: ParseOptions) -> Vec<String> {
    let mut args = vec![
        "parse".into(),
        "--quiet".into(),
        format!("--format={}", options.format),
    ];
    if !options.ocr {
        args.push("--no-ocr".into());
    } else if !options.ocr_language.is_empty() {
        args.push(format!("--ocr-language={}", options.ocr_language));
    }
    if !options.target_pages.is_empty() {
        args.push(format!("--target-pages={}", options.target_pages));
    }
    if !options.password.is_empty() {
        args.push(format!("--password={}", options.password));
    }
    args.push("--".into());
    args.push(options.file);
    args
}

#[tauri::command]
async fn lit_version() -> Result<String, String> {
    run_program("lit", vec!["--version".into()]).await
}

#[tauri::command]
async fn install_liteparse() -> Result<(), String> {
    run_program("cargo", vec!["install".into(), "liteparse".into()])
        .await
        .map(|_| ())
}

#[tauri::command]
async fn parse_document(options: ParseOptions) -> Result<String, String> {
    run_program("lit", parse_args(options)).await
}

#[tauri::command]
fn save_text(path: String, contents: String) -> Result<(), String> {
    std::fs::write(path, contents).map_err(|e| e.to_string())
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_opener::init())
        .plugin(tauri_plugin_dialog::init())
        .invoke_handler(tauri::generate_handler![
            lit_version,
            install_liteparse,
            parse_document,
            save_text
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
