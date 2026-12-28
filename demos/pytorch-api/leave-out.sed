# the client address and port differ on every run, and so does the process number
s/[0-9.]*:[0-9]* - /CLIENT - /
s/server process \[[0-9]*\]/server process [N]/
