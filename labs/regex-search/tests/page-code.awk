# Print the lines of each code block of a Markdown page. A block is a fence of three backticks at the
# start of a line, with bash or text. Every other line that could show as code is printed too, and so
# turns the test red: another fence, an indented or quoted line, HTML.
inside && /^```$/ { inside = 0; next }
inside { if (NF) print; next }
/^```(bash|text)$/ { inside = 1; next }
/```|~~~|    |\t|^ *>|<[A-Za-z!\/]/ { print }
