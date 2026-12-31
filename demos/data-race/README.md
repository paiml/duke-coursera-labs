# A data race that Rust refuses, then the repair with Arc and Mutex

`demo.sh` builds the program three times: three threads that take one vector (refused), the vector
shared with `Arc` alone (refused), and `Arc` with `Mutex`, which runs.

    cp -r . /some/empty/folder && sh /some/empty/folder/demo.sh
