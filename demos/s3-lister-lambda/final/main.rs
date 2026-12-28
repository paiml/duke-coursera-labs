//! A Lambda function that returns the names of the S3 buckets of the account.
use aws_config::BehaviorVersion;
use lambda_runtime::{run, service_fn, Error, LambdaEvent};
use serde::{Deserialize, Serialize};

#[derive(Deserialize)]
struct Request {
    command: String,
}

#[derive(Serialize)]
struct Response {
    buckets: Vec<String>,
}

async fn list_buckets(client: &aws_sdk_s3::Client) -> Result<Vec<String>, Error> {
    let output = client.list_buckets().send().await?;
    let names = output
        .buckets()
        .iter()
        .filter_map(|bucket| bucket.name().map(String::from))
        .collect();
    Ok(names)
}

async fn handler(
    client: &aws_sdk_s3::Client,
    event: LambdaEvent<Request>,
) -> Result<Response, Error> {
    let command = event.payload.command;
    if command != "list" {
        return Err(format!("unknown command: {command}").into());
    }
    let buckets = list_buckets(client).await?;
    println!("found {} buckets", buckets.len());
    Ok(Response { buckets })
}

#[tokio::main]
async fn main() -> Result<(), Error> {
    // the client is made once and used again by every call to this copy of the function
    let config = aws_config::load_defaults(BehaviorVersion::latest()).await;
    let client = aws_sdk_s3::Client::new(&config);
    run(service_fn(|event| handler(&client, event))).await
}
