import os, sys
if "/e/run.sh" not in open("/proc/1/cmdline").read():
    sys.exit("refuse: run only via run.sh as the container command")
import os, signal, subprocess, time
from unittest.mock import MagicMock

def stop_tree(proc, sig=signal.SIGTERM):
    pid = proc.pid
    # type(), not operator.index(): index() turns MagicMock into 1
    if type(pid) is not int or pid <= 1:
        raise ValueError(f"refuse to signal pid={pid!r}")
    try:
        pgid = os.getpgid(pid)
    except ProcessLookupError:
        return
    if pgid == pid:          # proc is its own group leader: kill the group
        os.killpg(pgid, sig)
    else:                    # shares our group: hit only the process
        os.kill(pid, sig)

victim = subprocess.Popen(["sleep", "300"], start_new_session=True)
try:
    stop_tree(MagicMock())
except ValueError as e:
    print("mock:", e)
child = subprocess.Popen(["sh", "-c", "sleep 300 & sleep 300 & wait"], start_new_session=True)
time.sleep(0.2)
stop_tree(child)
time.sleep(0.2)
print("child group rc:", child.poll(), "| unrelated victim alive:", victim.poll() is None)
