//! Check file modes and required files against rules.json, and report each problem once.
use serde::Deserialize;
use std::{ffi::OsString, fs, os::unix::fs::PermissionsExt};

#[derive(Deserialize)]
struct Rule {
    path_glob: String,
    mode: String,
    required_files: Vec<String>,
}

fn main() {
    let text = fs::read_to_string("rules.json").expect("rules.json");
    let rules: Vec<Rule> = serde_json::from_str(&text).expect("valid rules");
    let mut problems = 0;
    for rule in rules {
        let wanted = u32::from_str_radix(&rule.mode, 8).expect("octal mode");
        let mut seen: Vec<OsString> = Vec::new();
        for path in glob::glob(&rule.path_glob).expect("glob pattern").flatten() {
            // the mode also carries the file type, so keep only the nine permission bits
            let mode = fs::metadata(&path).expect("metadata").permissions().mode() & 0o777;
            if mode != wanted {
                println!("[FAIL] {}: mode {mode:o}, rule wants {wanted:o}", path.display());
                problems += 1;
            }
            seen.extend(path.file_name().map(OsString::from));
        }
        for file in &rule.required_files {
            if !seen.iter().any(|name| name == file.as_str()) {
                println!("[FAIL] {}: required file {file} not found", rule.path_glob);
                problems += 1;
            }
        }
    }
    println!("{problems} problems");
}
