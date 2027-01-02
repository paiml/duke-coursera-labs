use rust_assistant::mean;

#[test]
fn a_half_is_kept() {
    assert_eq!(mean(&[1, 2]), Some(1.5));
}

#[test]
fn no_values_no_mean() {
    assert_eq!(mean(&[]), None);
}
