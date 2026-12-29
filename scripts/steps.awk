# Reads a steps.toml and prints all it types or sends, in order. A line in any other form is an error.
function bad() { printf "%s:%d: cannot be read and compared: %s\n", FILENAME, FNR, $0 > "/dev/stderr"; red = 1 }
# the value of the TOML string on this line; in double quotes a backslash stands before " or another backslash
function value(v, out, i, c, plain) {
  v = $0; sub(/^[a-z_]+ = /, "", v); plain = substr(v, 1, 1) == "\047"; v = substr(v, 2, length(v) - 2)
  if (plain) return v
  for (i = 1; i <= length(v); i++) {
    c = substr(v, i, 1)
    if (c == "\\") c = substr(v, ++i, 1)
    out = out c
  }
  return out
}
# 1 when the line is KEY = one string on one line
function string(key) { return $0 ~ ("^" key " = \"([^\"\\\\]|\\\\[\"\\\\])*\"$") || $0 ~ ("^" key " = \047[^\047]*\047$") }
$0 == "" || /^#/ { next }
/"""|\047\047\047/ { bad(); next }
$0 == "[environment]" || $0 == "[[pane]]" { kind = ""; next }
$0 == "[[step]]" { if (from != "") bad(); from = ""; kind = ""; typed = 0; next }
/^kind = "(run|start|ready|stop|keys|edit|layout)"$/ { kind = value(); next }
(kind == "run" || kind == "start") && !typed && string("type") {
  typed = 1
  if (value() != "clear") print value()
  next
}
kind == "keys" && string("text") { print "> text: " value(); next }
kind == "keys" && /^keys = \["[^"\\]*"(, "[^"\\]*")*\]$/ {
  v = $0; sub(/^keys = \["/, "", v); sub(/"\]$/, "", v); gsub(/", "/, " ", v); print "> keys: " v; next
}
kind == "ready" && /^text = / { next }
kind == "stop" && /^key = "ctrl:[cd]"$/ { next }
kind == "edit" && /^from = "[^"\\]*"$/ { from = value(); next }
kind == "edit" && from != "" && /^to = "[^"\\]*"$/ { print "> edit: " from " -> " value(); from = ""; next }
$0 == "prepare = \"sh prepare.sh\"" { next }
/^(schema_version|demo|tier|image|network|network_reason|workdir|cols|rows|env|id|exit|timeout_s|varies|why|terminal) = / { next }
/^(of|wait_text|mark|name|role|height_pct|heights|focus|zoom|unzoom) = / { next }
{ bad() }
END { if (from != "") bad(); exit red }
