#[test]
fn main_prints_sum_and_difference() {
    let out = std::process::Command::new(env!("CARGO_BIN_EXE_codespace-rust"))
        .output()
        .unwrap();
    assert!(out.status.success());
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "sum: 14\ndifference: 6\n"
    );
}
