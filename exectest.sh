# Called from run.sh (PID 1 of the container). Shows when bash -c stays in the process list.
grep -q /e/run.sh /proc/1/cmdline || { echo "refuse: run via run.sh"; exit 99; }
P=marker-zz9-not-running
t() { local out; out=$(bash -c "$1"); printf '%-40s found=%s\n' "$1" "$(printf '%s' "$out" | grep -c "$P")"; }
t "pgrep -fa '$P'"
t "true && pgrep -fa '$P'"
t "pgrep -fa '$P'; echo"
bash -c "pgrep -fa '$P' >/tmp/o.txt"; printf '%-40s found=%s\n' "pgrep -fa '$P' >/tmp/o.txt" "$(grep -c "$P" /tmp/o.txt)"
t "pgrep -fa '$P' 2>&1"
t "trap 'echo' EXIT; pgrep -fa '$P'"
t "pgrep -fa '$P' | cat"
