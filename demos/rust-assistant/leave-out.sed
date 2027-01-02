# Cargo prints the folder of the crate, which differs from run to run.
s|^\( *Compiling [^ ]* [^ ]*\) (.*)$|\1 (<path>)|
# Build and test times differ from run to run.
s|\(target(s) in\) [0-9.]*s$|\1 <time>|
s|\(; finished in\) [0-9.]*s$|\1 <time>|
# The hash in the name of a test program differs from machine to machine.
s|\(target/debug/deps/[a-z_]*\)-[0-9a-f]*)|\1-<hash>)|
s|\(target/debug/build/[a-z_-]*\)/[0-9a-f]*\(/out/[a-z_]*\)-[0-9a-f]*)|\1/<hash>\2-<hash>)|
# The same for a check, and the number of a test thread differs from run to run.
s|^\( *Checking [^ ]* [^ ]*\) (.*)$|\1 (<path>)|
s|^\(thread '[a-z_]*'\) ([0-9]*)|\1 (<id>)|
