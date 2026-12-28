# The image's Python patch release and the versions of helpers that are not pinned.
s/^platform linux -- Python 3\.12\.[0-9]*, pytest-9\.2\.0, pluggy-[0-9.]*/platform linux -- Python 3.12, pytest-9.2.0, pluggy/
s/coverage: platform linux, python 3\.12\.[0-9a-z.-]*/coverage: platform linux, python 3.12/
/^plugins: /d
# How long a test run took.
s/ in [0-9.]*s =/ in N s =/
# pip's own notes, when it prints one.
/^\[notice\]/d
