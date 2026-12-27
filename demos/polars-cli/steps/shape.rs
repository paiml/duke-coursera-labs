use polars_cli::calculate;

#[test]
fn one_row_per_species() {
    let table = calculate("iris.csv").unwrap();
    assert_eq!(table.shape(), (3, 5));
}
