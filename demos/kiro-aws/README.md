# Kiro CLI: install, sign-in options, and AWS command line tasks

    sh demo.sh

It installs a pinned Kiro CLI release with a checked download and prints the options of `kiro-cli login`.
It does **not** sign in and does not start a chat: both need an account. Then it runs the kind of AWS
commands a learner asks an assistant for, against moto, a local stand-in for S3 and DynamoDB. It needs
Docker only; no AWS account.
