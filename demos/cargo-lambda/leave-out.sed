# What differs from run to run: the id of the request, and the times of the build and the test.
s/"req_id":"[^"]*"/"req_id":"ID"/
# The list of crates being compiled depends on the versions of that day, and its order on the processors.
/^ *Compiling /d
s|\(target(s) in\) [0-9.]*s$|\1 <time>|
s|\(; finished in\) [0-9.]*s$|\1 <time>|
