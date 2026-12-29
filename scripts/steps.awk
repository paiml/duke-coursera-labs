# Reads a steps.toml and prints all it types or sends, in order. A line in any other form is an error.
function bad() { printf "%s:%d: cannot be read and compared: %s\n", FILENAME, FNR, $0 > "/dev/stderr"; red = 1 }
function value(v) { v = $0; sub(/^[a-z_]+ = ./, "", v); return substr(v, 1, length(v) - 1) }
$0 == "" || /^#/ { next }
/"""|\047\047\047/ { bad(); next }
$0 == "[environment]" || $0 == "[[pane]]" { next }
$0 == "[[step]]" { if (from != "") bad(); from = ""; kind = ""; next }
/^kind = "(run|start|ready|stop|keys|edit|layout)"$/ { kind = value(); next }
(kind == "run" || kind == "start") && (/^type = "[^"\\]*"$/ || /^type = \047[^\047]*\047$/) {
  if (value() != "clear") print value()
  next
}
kind == "keys" && (/^text = "[^"\\]*"$/ || /^text = \047[^\047]*\047$/) { print "> keys: " value(); next }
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
