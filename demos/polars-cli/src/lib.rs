use polars::prelude::*;

/// The mean of each measurement, one row per species.
pub fn calculate(path: &str) -> PolarsResult<DataFrame> {
    CsvReadOptions::default()
        .with_has_header(true)
        .try_into_reader_with_file_path(Some(path.into()))?
        .finish()?
        .lazy()
        .group_by([col("species")])
        .agg([
            col("sepal_length").mean(),
            col("sepal_width").mean(),
            col("petal_length").mean(),
            col("petal_width").mean(),
        ])
        .sort(["species"], Default::default())
        .collect()
}
