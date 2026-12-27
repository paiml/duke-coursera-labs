pub fn read_name() -> String {
    let mut line = String::new();
    std::io::stdin()
        .read_line(&mut line)
        .expect("failed to read");
    line.trim().to_string()
}
