# Rust in a codespace: open, build, test

`.devcontainer/devcontainer.json` names the image a codespace starts from. Copy the folder `.devcontainer`
into your repository and create a codespace. `demo.sh` starts the same image with Docker on your own machine,
then makes a program with `cargo new`, adds two functions and tests them.

    sh demo.sh
