#!/bin/bash
d=$(mktemp -d)
{ echo out1; echo err1 >&2; } 2> "$d/err" | tee "$d/out" >/dev/null
echo "out=$(cat "$d/out") err=$(cat "$d/err")"
