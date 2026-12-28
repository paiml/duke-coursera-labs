# A Lambda function in Rust with Cargo Lambda

`demo.sh` creates a project from one version of the Cargo Lambda template, tests it, starts the local server, calls the
function and builds the release program. All of it runs on your own machine; no AWS account is needed. It downloads
Cargo Lambda and Zig and checks both against `tools.sha256`. `hello/` is the project it creates.

    sh demo.sh

Putting the function into AWS needs an AWS account, and you delete the function and its role afterwards, in the AWS
console. These two commands are **not run by the tests**:

    cargo lambda deploy
    cargo lambda invoke --remote hello --data-ascii '{"command": "hi"}'
