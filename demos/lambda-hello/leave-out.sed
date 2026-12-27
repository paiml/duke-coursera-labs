# Docker gives the started container a new id on every run.
s/^[0-9a-f]\{64\}$/<container id>/
