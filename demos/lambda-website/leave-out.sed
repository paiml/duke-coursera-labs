# Docker's new container id, the clock in the page, and the headers that carry a date or a version.
s/^[0-9a-f]\{64\}$/<container id>/
s/Built at [0-9:]* UTC/Built at HH:MM:SS UTC/g
/^Date: /d
/^Server: /d
