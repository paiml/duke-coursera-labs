# Cargo prints the folder of the crate, which differs from run to run.
s|^\( *Compiling [^ ]* [^ ]*\) (.*)$|\1 (<path>)|
# Build and test times differ from run to run.
s|\(target(s) in\) [0-9.]*s$|\1 <time>|
s|\(; finished in\) [0-9.]*s$|\1 <time>|
# The hash in the name of a test program differs from machine to machine.
s|\(target/debug/deps/[a-z_]*\)-[0-9a-f]*)|\1-<hash>)|
s|\(target/debug/build/[a-z_-]*\)/[0-9a-f]*\(/out/[a-z_]*\)-[0-9a-f]*)|\1/<hash>\2-<hash>)|
# The number of the thread in a panic message differs from run to run.
s|^\(thread '[^']*'\) ([0-9]*) \(panicked\)|\1 (<id>) \2|
