import os, sys
if "/e/run.sh" not in open("/proc/1/cmdline").read():
    sys.exit("refuse: run only via run.sh as the container command")
import os, signal, subprocess, time
from unittest.mock import MagicMock
m = MagicMock()
print("int(MagicMock().pid) =", int(m.pid))
try:
    import operator; print("operator.index(MagicMock()) =", operator.index(m.pid))
except Exception as e: print("index err", e)
print("my pid", os.getpid(), "getpgid(1) =", os.getpgid(1))
# victims: unrelated processes in their own sessions
vs = [subprocess.Popen(["sleep","300"], start_new_session=True) for _ in range(3)]
time.sleep(0.2)
calls = []
real = os.kill
def spy_kill(pid, sig): calls.append(("kill", pid, sig)); return real(pid, sig)
# killpg(pgid) is kill(-pgid); show what pgid we pass
pgid = os.getpgid(m.pid)
print("killpg target pgid =", pgid, "=> syscall kill(%d, SIGTERM)" % -pgid)
signal.signal(signal.SIGTERM, signal.SIG_IGN)  # survive our own broadcast if not pid1
os.killpg(pgid, signal.SIGTERM)
time.sleep(0.3)
for v in vs:
    print("victim", v.pid, "pgid", v.pid, "returncode", v.poll())
