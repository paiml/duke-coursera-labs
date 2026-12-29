# A Rust Lambda function that lists S3 buckets

    sh demo.sh

Part one makes the project, calls it under `make watch`, changes a line and calls again. Part two adds the AWS
SDK, shows the compile error of a handler that is not `async`, and lists the buckets of a local stand-in. Part
three builds for arm64, shows the policy the function needs and what git would take.
It needs `curl`, `git`, `make`, `file`, `rustup`, `script` and Docker; no AWS account. `make deploy` needs one
and is **not run**.
