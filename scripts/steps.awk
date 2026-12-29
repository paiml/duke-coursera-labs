# Reads a steps.toml strictly and prints what it types and sends: "cmd X", "keys a b", "text X" or "edit F -> T". A closed
# part of TOML: known sections and keys, one value to a line in one form, else an error. Call with -v demo=NAME.
function bad(why) { printf "%s:%d: %s: %s\n", FILENAME, FNR, why, $0 > "/dev/stderr"; red = 1 }
# takes one string off the front of rest into str; 0 when rest does not start with one
function string(    q, c, i) {
  q = substr(rest, 1, 1); str = ""
  if (q != "\"" && q != "\047") return 0
  for (i = 2; i <= length(rest); i++) {
    c = substr(rest, i, 1)
    if (c == q) { rest = substr(rest, i + 1); return 1 }
    if (c == "\\" && q == "\"") { c = substr(rest, ++i, 1); if (c != "\"" && c != "\\") return 0 }
    str = str c
  }
  return 0
}
# takes TEXT off the front of rest; 0 when it is not there
function take(text) { if (index(rest, text) != 1) return 0; rest = substr(rest, length(text) + 1); return 1 }
# reads rest in the one form of its type and leaves the value in str
function value(type,    all, sep, n) {
  if (type == "s") return string() && rest == ""
  if (type == "n") { str = rest; return rest ~ /^[0-9]+$/ }
  if (type == "t") { str = rest; return rest == "true" }
  if (type == "l") {  # ["a", "b"]: no item holds a space, so the joined list reads one way only
    if (!take("[")) return 0
    do { if (!string() || str == "" || index(str, " ")) return 0; all = all sep str; sep = " " } while (take(", "))
    str = all; return rest == "]"
  }
  if (!take("{ ")) return 0  # "e": { NAME = "text" }, "h": { name = 50 }
  do {
    if (!match(rest, /^[A-Za-z_][A-Za-z0-9_-]* = /)) return 0
    n = substr(rest, 1, RLENGTH - 3); rest = substr(rest, RLENGTH + 1)
    # a shell runs or prints these by itself, so they would act in the filmed shell without being typed
    if (type == "e" && n ~ /^(PROMPT_COMMAND|BASH_ENV|ENV|PS[0-4])$/) return 0
    if (type == "e" ? !string() : !sub(/^[0-9]+/, "", rest)) return 0
  } while (take(", "))
  return rest == " }"
}
# 1 when a shell would wait for more after this line: a quote left open, a backslash, pipe or && at its end
function unfinished(line,    i, c, q) {
  for (i = 1; i <= length(line); i++) {
    c = substr(line, i, 1)
    if (c == "\\" && q != "\047") i++
    else if (q == "" && (c == "\"" || c == "\047")) q = c
    else if (c == q) q = ""
  }
  return q != "" || i > length(line) + 1 || line ~ /(\||&&) *$/
}
# a section has ended: judge what was read in it and print what a step types or sends
function close_section(    k, may, n, names, i) {
  if (section == "" && (v["demo"] != demo || v["schema_version"] != "1")) bad("not schema_version 1 of demo " demo)
  if (section != "step") return
  k = v["kind"]
  if (!(k in of_kind)) { bad("a step without a known kind"); return }
  may = " !id !kind mark " of_kind[k] " "
  for (n in v) if (!index(may, " " n " ") && !index(may, " !" n " ")) bad("a " k " step with " n)
  split(may, names, " ")
  for (i in names) if (sub(/^!/, "", names[i]) && !(names[i] in v)) bad("a " k " step without " names[i])
  if ("key" in v && v["key"] !~ /^ctrl:[cd]$/) bad("key is not ctrl:c or ctrl:d")
  if (k == "run" || k == "start") {
    if (unfinished(v["type"]) || v["type"] ~ /(^|[^<])<<([^<]|$)/) bad("a command of more than one line: " v["type"])
    if (v["type"] != "clear") print "cmd " v["type"]
  }
  if (k == "keys" && ("keys" in v) == ("text" in v)) bad("a keys step needs keys or text, not both")
  if (k == "keys") print ("keys" in v) ? "keys " v["keys"] : "text " v["text"]
  if (k == "edit" && (v["from"] v["to"]) ~ / /) bad("a space in a file name")
  if (k == "edit") print "edit " v["from"] " -> " v["to"]
}
BEGIN {
  top = " schema_version:n demo:s tier:s "
  environment = " image:s network:s network_reason:s workdir:s cols:n rows:n env:e prepare:s "
  pane = " name:s role:s height_pct:n "
  step = " id:s kind:s type:s exit:n timeout_s:n varies:l why:s terminal:n of:s keys:l text:s wait_text:s mark:s " \
    "from:s to:s key:s heights:h focus:s zoom:s unzoom:t "
  # the keys of each kind beside id, kind and mark; ! marks one that must be there
  of_kind["run"] = of_kind["start"] = "!type exit timeout_s varies why terminal"
  of_kind["ready"] = "!of !text timeout_s"; of_kind["stop"] = "!of key exit timeout_s"
  of_kind["keys"] = "of keys text wait_text timeout_s"; of_kind["edit"] = "!from !to"
  of_kind["layout"] = "heights focus zoom unzoom"
}
$0 == "" || /^#/ { next }
$0 == "[environment]" || $0 == "[[pane]]" || $0 == "[[step]]" {
  close_section(); split("", v)
  section = $0; gsub(/[][]/, "", section)
  if (section == "environment" && environments++) bad("a second [environment]")
  next
}
{
  name = $0; sub(/ = .*/, "", name)
  known = section == "" ? top : section == "environment" ? environment : section == "pane" ? pane : step
  if ($0 !~ /^[a-z_]+ = / || !match(known, " " name ":.")) { bad("not a key of this section"); next }
  type = substr(known, RSTART + RLENGTH - 1, 1)
  rest = substr($0, length(name) + 4)
  if (!value(type)) { bad("the value is not in its one form"); next }
  if (name in v) bad("set twice")
  if (name == "id" && ids[str]++) bad("an id used twice")
  if (name == "prepare" && str != "sh prepare.sh") bad("prepare is not sh prepare.sh")
  v[name] = str
}
END { close_section(); exit red }
