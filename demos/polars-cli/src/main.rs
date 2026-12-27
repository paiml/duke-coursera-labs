use polars::prelude::PolarsResult;

fn main() -> PolarsResult<()> {
    println!("{}", polars_cli::calculate("iris.csv")?);
    Ok(())
}
