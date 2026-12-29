# the id of a request is new on every call
s/"req_id":"[^"]*"/"req_id":"ID"/
# Cargo's time is different on every run
s/ in \([0-9]*m \)\{0,1\}[0-9.]*s$//
