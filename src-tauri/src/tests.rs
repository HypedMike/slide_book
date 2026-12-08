use std::{fs, path::Path};

use super::*;

fn options(file: &str) -> ParseOptions {
    ParseOptions {
        file: file.into(),
        format: "text".into(),
        ocr: true,
        ocr_language: "eng".into(),
        target_pages: String::new(),
        password: String::new(),
    }
}

/// A `Lit` whose resources hold OCR data for the given languages only.
fn lit_with_languages(name: &str, languages: &[&str]) -> Lit {
    let resources = env::temp_dir().join(format!("slide-book-{name}-{}", std::process::id()));
    let tessdata = resources.join("tessdata");
    fs::create_dir_all(&tessdata).unwrap();
    for language in languages {
        fs::write(tessdata.join(format!("{language}.traineddata")), b"").unwrap();
    }
    Lit {
        program: PathBuf::new(),
        resources,
    }
}

/// The real `lit` and files prepared by `scripts/prepare-lit.mjs`.
fn bundled_lit() -> Lit {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let target = env!("TAURI_ENV_TARGET_TRIPLE");
    let suffix = env::consts::EXE_SUFFIX;
    Lit {
        program: root.join(format!("binaries/slide-book-lit-{target}{suffix}")),
        resources: root.join("resources/lit"),
    }
}

fn fixture() -> String {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("fixtures/hello.pdf")
        .display()
        .to_string()
}

#[test]
fn reads_options_in_the_shape_the_interface_sends() {
    let options: ParseOptions = serde_json::from_str(
        r#"{"file":"a.pdf","format":"json","ocr":false,
            "ocrLanguage":"ita","targetPages":"2","password":"x"}"#,
    )
    .unwrap();
    assert_eq!(options.ocr_language, "ita");
    assert_eq!(options.target_pages, "2");
}

#[test]
fn uses_bundled_data_when_it_has_every_language() {
    let lit = lit_with_languages("all", &["eng", "ita"]);
    let mut request = options("a.pdf");
    request.ocr_language = " eng+ita ".into();
    let args = parse_args(request, &lit);

    let tessdata = lit.resources.join("tessdata");
    assert!(args.contains(&"--ocr-language=eng+ita".to_string()));
    assert!(args.contains(&format!("--tessdata-path={}", tessdata.display())));
}

#[test]
fn leaves_the_data_directory_to_lit_if_a_language_is_missing() {
    let lit = lit_with_languages("some", &["eng"]);
    let mut request = options("a.pdf");
    request.ocr_language = "eng+fra".into();
    let args = parse_args(request, &lit);

    assert!(!args.iter().any(|arg| arg.starts_with("--tessdata-path")));
}

#[test]
fn defaults_to_english_when_the_language_is_blank() {
    let lit = lit_with_languages("blank", &["eng"]);
    let mut request = options("a.pdf");
    request.ocr_language = "  ".into();

    assert!(parse_args(request, &lit).contains(&"--ocr-language=eng".to_string()));
}

#[test]
fn passes_only_the_options_that_are_set() {
    let lit = lit_with_languages("none", &[]);
    let mut request = options("a.pdf");
    request.ocr = false;

    assert_eq!(
        parse_args(request, &lit),
        ["parse", "--quiet", "--format=text", "--no-ocr", "--", "a.pdf"]
    );
}

#[test]
fn keeps_a_file_name_that_looks_like_a_flag_as_a_file() {
    let lit = lit_with_languages("flag", &[]);
    let mut request = options("--output=elsewhere");
    request.target_pages = "1-5".into();
    request.password = "secret".into();
    let args = parse_args(request, &lit);

    assert!(args.contains(&"--target-pages=1-5".to_string()));
    assert!(args.contains(&"--password=secret".to_string()));
    assert_eq!(args[args.len() - 2..], ["--", "--output=elsewhere"]);
}

#[test]
fn saves_text_and_reports_failures() {
    let path = env::temp_dir().join(format!("slide-book-save-{}.md", std::process::id()));
    save_text(path.display().to_string(), "# Title".into()).unwrap();
    assert_eq!(fs::read_to_string(&path).unwrap(), "# Title");
    fs::remove_file(&path).unwrap();

    let missing = path.join("no-such-directory/file.md");
    assert!(save_text(missing.display().to_string(), String::new()).is_err());
}

#[test]
fn bundled_lit_parses_a_pdf() {
    let lit = bundled_lit();
    let args = parse_args(options(&fixture()), &lit);
    let text = tauri::async_runtime::block_on(lit.run(args)).unwrap();

    assert!(text.contains("Hello from the test fixture"), "{text}");
}

#[test]
fn bundled_lit_returns_its_error_message() {
    let lit = bundled_lit();
    let args = parse_args(options("no-such-file.pdf"), &lit);
    let error = tauri::async_runtime::block_on(lit.run(args)).unwrap_err();

    assert!(!error.trim().is_empty());
}

#[test]
fn bundled_data_covers_the_offline_languages() {
    assert!(bundled_lit().tessdata("eng+ita").is_some());
}
