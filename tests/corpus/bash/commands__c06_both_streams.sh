#!/bin/bash
f=$(mktemp)
{ echo out-line; echo err-line >&2; } > "$f" 2>&1
cat "$f"
ls /nope_nope > "$f" 2>&1
echo "rc=$?"
grep -c nope "$f"
rm -f "$f"
