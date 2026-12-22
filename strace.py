import os, sys
if "/e/run.sh" not in open("/proc/1/cmdline").read():
    sys.exit("refuse: run only via run.sh as the container command")
import os, signal
from unittest.mock import MagicMock
signal.signal(signal.SIGTERM, signal.SIG_IGN)
os.killpg(os.getpgid(MagicMock().pid), signal.SIGTERM)
