import re

def self_matches(command: str, pattern: str) -> bool:
    # pgrep -f сверяет регулярку с /proc/PID/cmdline, где NUL заменены пробелами.
    # Обёртка агента в списке процессов выглядит как "/bin/bash -c <команда>".
    return re.search(pattern, "/bin/bash -c " + command) is not None

cases = [
    ("until ! pgrep -f reparse-all; do sleep 5; done", "reparse-all"),
    ("until ! pgrep -f '[r]eparse-all'; do sleep 5; done", "[r]eparse-all"),
    ("pgrep -f '^python3 worker.py'", "^python3 worker.py"),
    ("pgrep -f 'a.b'", "a.b"),
]
for cmd, pat in cases:
    print(f"{self_matches(cmd, pat)!s:5}  {pat}")
