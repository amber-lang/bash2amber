#!/bin/bash
d=$(mktemp -d)
exec > "$d/run.log" 2>&1
echo "stdout line"
echo "stderr line" >&2
ls /definitely/not/here 2>/dev/null
exec >/dev/tty 2>/dev/null || true
cat "$d/run.log" | sed 's/^/log: /'
