# The jobs of a workflow that the gate job does not need, one per line.
/^jobs:/ { injobs = 1; next }
injobs && /^[^ #]/ { injobs = 0 }
injobs && /^  [^ #][^:]*:[ \t]*(#.*)?$/ { job = $1; sub(/:$/, "", job); jobs[++n] = job; next }
injobs && /^  [^ #]/ { job = ""; print "(a job line that cannot be read: " $0 ")"; next }
injobs && job == "gate" && /^    needs: \[.*\]/ {
  list = $0; sub(/^    needs: \[/, "", list); sub(/\].*$/, "", list)
  split(list, need, /[ ,]+/); for (i in need) needed[need[i]] = 1; seen = 1 }
END {
  if (!seen) { print "(no gate job with a needs list)"; exit }
  for (i = 1; i <= n; i++) if (jobs[i] != "gate" && !(jobs[i] in needed)) print jobs[i] }
