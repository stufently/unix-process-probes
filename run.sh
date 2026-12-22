#!/bin/bash
# Evidence for the article. docker run --rm --network none -u 1000:1000 -v "$PWD":/e:ro IMAGE bash /e/run.sh
# Guard: this script must be PID 1 of its own PID namespace, i.e. the container's
# command. With --pid=host (or on a host) $$ is never 1, so it refuses.
[ "$$" = 1 ] || { echo "refuse: run as the container command in its own PID namespace"; exit 99; }
echo "== versions"; uname -r; bash --version | head -1; python3 -V; pgrep -V; jq --version 2>&1 || true
echo "== pid1: $(cat /proc/1/comm)"
PAT=marker-zz9-not-running
echo "== A1: simple command via bash -c (may exec without fork)"
bash -c "pgrep -fa '$PAT'"; echo "rc=$?"
echo "== A2: compound command via bash -c (like an agent's Bash tool)"
bash -c "pgrep -fa '$PAT'; echo inner_rc=\$?"
echo "== A3: same with -A (ignore ancestors)"
bash -c "pgrep -Afa '$PAT'; echo inner_rc=\$?"
echo "== A4: bracket trick"
BR="[${PAT:0:1}]${PAT:1}"
bash -c "pgrep -fa '$BR'; echo inner_rc=\$?"
echo "== A5: until-loop with timeout guard"
timeout 3 bash -c "n=0; until ! pgrep -f '$PAT' >/dev/null; do n=\$((n+1)); sleep 0.5; done; echo loop_exited"; echo "timeout_rc=$?"
echo "== A6: pkill -f kills own wrapper"
bash -c "pkill -f '$PAT'; echo after_pkill_this_line_never_prints"; echo "outer_rc=$? (143=SIGTERM)"
echo "== B: pkill -x sleep hits every sleep of the uid"
sleep 300 & a=$!; sleep 301 & b=$!; sleep 8 & c=$!
pkill -x sleep; sleep 0.3
for p in $a $b $c; do kill -0 $p 2>/dev/null && echo "$p alive" || echo "$p dead"; done
echo "== C: MagicMock pid"
python3 /e/mock.py
echo "== D: strace of os.killpg(os.getpgid(MagicMock().pid))"
( trap '' TERM; strace -f -o /tmp/s.txt -e trace=kill,getpgid python3 /e/strace.py ); grep -E 'getpgid|kill\(' /tmp/s.txt
echo "== E: guarded stop_tree"
python3 /e/safe.py
echo "== F: hook core"
python3 /e/selfmatch.py
echo "== G: when does bash -c keep itself in the process list"
bash /e/exectest.sh
