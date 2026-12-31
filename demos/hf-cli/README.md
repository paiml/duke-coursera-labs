# The hf command: who am I, what is in a repository, download, and the local cache

`demo.sh` installs `huggingface_hub` 2.8.0 and runs `hf` without an account against one public model
at a named revision. `huggingface-cli`, the old command, is not part of this version.

    sh demo.sh

`hf auth login` is shown up to its first question and left with Ctrl+C. Logging in, `hf repos create` and
`hf upload` need an account and a token; they are not run here.
