use polars_cli::calculate;

#[test]
fn six_columns() {
    let table = calculate("iris.csv").unwrap();
    assert_eq!(table.shape(), (3, 6)); // wrong on purpose
}
