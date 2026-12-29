# A Rust Lambda function with Polars: test, check, call

    sh demo.sh

It tests the function, runs Clippy on a first draft and on the repaired code, starts the local Lambda server
of Cargo Lambda and calls the function twice. No AWS account is needed. `.devcontainer/devcontainer.json`
sets up VS Code with the AWS Toolkit and rust-analyzer. Deploying and calling it from the Toolkit needs an
account and is **not run by the tests**.
