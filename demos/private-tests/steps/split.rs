use std::io::stdin;

pub fn read_name() -> String {
    let mut line = String::new();
    stdin().read_line(&mut line).expect("failed to read");
    clean(&line)
}

fn clean(line: &str) -> String {
    line.trim().to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn removes_the_line_break() {
        assert_eq!(clean("Ada\n"), "Ada");
    }

    #[test]
    fn empty_input_stays_empty() {
        assert_eq!(clean(""), "");
    }
}
