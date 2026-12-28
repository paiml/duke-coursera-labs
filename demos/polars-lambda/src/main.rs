//! A Lambda function: which cities have more orders than the number in the event?
use lambda_runtime::{run, service_fn, Error, LambdaEvent};
use polars::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Deserialize)]
struct Request {
    filter: i64,
}

#[derive(Serialize)]
struct Response {
    summary: String,
}

fn cities_above(filter: i64) -> PolarsResult<Vec<String>> {
    let orders = df!(
        "city" => ["Lisbon", "Boston", "Helsinki", "Porto"],
        "orders" => [3_i64, 8, 12, 5],
    )?;
    let kept = orders
        .lazy()
        .filter(col("orders").gt(lit(filter)))
        .collect()?;
    let cities = kept.column("city")?.str()?;
    Ok(cities.iter().flatten().map(String::from).collect())
}

fn summary(cities: &[String]) -> String {
    if cities.is_empty() {
        "none".to_string()
    } else {
        cities.join(", ")
    }
}

async fn handler(event: LambdaEvent<Request>) -> Result<Response, Error> {
    let cities = cities_above(event.payload.filter)?;
    Ok(Response {
        summary: summary(&cities),
    })
}

#[tokio::main]
async fn main() -> Result<(), Error> {
    run(service_fn(handler)).await
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn five_keeps_two_cities() {
        assert_eq!(cities_above(5).unwrap(), ["Boston", "Helsinki"]);
    }

    #[test]
    fn nothing_above_a_hundred() {
        assert_eq!(summary(&cities_above(100).unwrap()), "none");
    }
}
