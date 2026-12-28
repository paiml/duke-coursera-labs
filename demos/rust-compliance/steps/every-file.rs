//! Before: the whole mode is compared, and the required files are looked for beside every file.
use serde::Deserialize;
use std::{fs, os::unix::fs::PermissionsExt};

#[derive(Deserialize)]
struct Rule {
    path_glob: String,
    mode: String,
    required_files: Vec<String>,
}

fn main() {
    let text = fs::read_to_string("rules.json").expect("rules.json");
    let rules: Vec<Rule> = serde_json::from_str(&text).expect("valid rules");
    for rule in rules {
        let wanted = u32::from_str_radix(&rule.mode, 8).expect("octal mode");
        for path in glob::glob(&rule.path_glob).expect("glob pattern").flatten() {
            let mode = fs::metadata(&path).expect("metadata").permissions().mode();
            if mode != wanted {
                println!("[FAIL] incorrect permissions: {}", path.display());
            }
            for file in &rule.required_files {
                if !path.join(file).exists() {
                    println!("[FAIL] required file {file} not found");
                }
            }
        }
    }
}
