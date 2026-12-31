#[test]
fn borrow_fixed_prints_first_and_len() {
    let out = std::process::Command::new(env!("CARGO_BIN_EXE_borrow_fixed"))
        .output()
        .unwrap();
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout), "first is 70, of 4\n");
}
