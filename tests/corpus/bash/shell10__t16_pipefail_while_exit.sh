#!/bin/bash
set -o pipefail
out=$(printf 'ok\n' | grep ok | wc -l)
echo "matched=$out"
if printf 'x\n' | grep -q nomatch; then echo yes; else echo "no match rc=$?"; fi
printf 'a\n' | grep a | sort >/dev/null && echo "pipe ok"
