# A Rust Lambda function that lists S3 buckets, in three parts

    sh demo.sh

Part one makes the project with Cargo Lambda, adds a Makefile and calls the first function locally. Part two
adds the AWS SDK, shows the compiler error of a missing `async`, then lists two buckets from moto, a local
stand-in for S3. Part three builds for ARM64 and prepares the files to check in. It needs Docker, `curl`,
`rustup` and `git`; no AWS account. Deploying (`make deploy`), giving the function's role the permission in
`policy.json` and calling it on AWS need an account and are **not run by the tests**.
