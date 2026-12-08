use std::{env, path::PathBuf, process::Command};

use serde::Deserialize;
use tauri::{AppHandle, Manager};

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

/// The `lit` shipped with the app, and the files it needs at run time.
struct Lit {
    program: PathBuf,
    resources: PathBuf,
}

impl Lit {
    fn locate(app: &AppHandle) -> Result<Self, String> {
        let exe = env::current_exe().map_err(|e| e.to_string())?;
        let name = format!("slide-book-lit{}", env::consts::EXE_SUFFIX);
        Ok(Self {
            program: exe.with_file_name(name),
            resources: app
                .path()
                .resource_dir()
                .map_err(|e| e.to_string())?
                .join("lit"),
        })
    }

    /// The bundled OCR data, if it covers every requested language. Otherwise
    /// `lit` uses its per-user directory and downloads what is missing, which
    /// it must not do inside the installed app.
    fn tessdata(&self, languages: &str) -> Option<PathBuf> {
        let dir = self.resources.join("tessdata");
        languages
            .split('+')
            .all(|language| dir.join(format!("{language}.traineddata")).is_file())
            .then_some(dir)
    }

    /// Runs `lit` off the UI thread and returns its stdout, or stderr on failure.
    async fn run(self, args: Vec<String>) -> Result<String, String> {
        tauri::async_runtime::spawn_blocking(move || {
            let mut command = Command::new(&self.program);
            command
                .args(args)
                .env("PATH", search_path())
                .env("PDFIUM_LIB_PATH", &self.resources);
            // Don't flash a console window for each command (CREATE_NO_WINDOW).
            #[cfg(windows)]
            std::os::windows::process::CommandExt::creation_flags(&mut command, 0x0800_0000);
            let output = command
                .output()
                .map_err(|e| format!("Could not run lit: {e}"))?;
            if output.status.success() {
                Ok(String::from_utf8_lossy(&output.stdout).into_owned())
            } else {
                Err(String::from_utf8_lossy(&output.stderr).into_owned())
            }
        })
        .await
        .map_err(|e| e.to_string())?
    }
}

/// Apps launched from Finder don't inherit the shell PATH, so add the usual
/// locations of the converters `lit` calls (LibreOffice, ImageMagick).
fn search_path() -> std::ffi::OsString {
    let current = env::var_os("PATH").unwrap_or_default();
    let dirs = env::split_paths(&current)
        .chain(["/opt/homebrew/bin", "/usr/local/bin"].map(PathBuf::from));
    env::join_paths(dirs).unwrap_or(current)
}

fn parse_args(options: ParseOptions, lit: &Lit) -> Vec<String> {
    let mut args = vec![
        "parse".into(),
        "--quiet".into(),
        format!("--format={}", options.format),
    ];
    if !options.ocr {
        args.push("--no-ocr".into());
    } else {
        let language = match options.ocr_language.trim() {
            "" => "eng",
            language => language,
        };
        args.push(format!("--ocr-language={language}"));
        if let Some(dir) = lit.tessdata(language) {
            args.push(format!("--tessdata-path={}", dir.display()));
        }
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
async fn lit_version(app: AppHandle) -> Result<String, String> {
    Lit::locate(&app)?.run(vec!["--version".into()]).await
}

#[tauri::command]
async fn parse_document(app: AppHandle, options: ParseOptions) -> Result<String, String> {
    let lit = Lit::locate(&app)?;
    let args = parse_args(options, &lit);
    lit.run(args).await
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
            parse_document,
            save_text
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}

#[cfg(test)]
mod tests;
