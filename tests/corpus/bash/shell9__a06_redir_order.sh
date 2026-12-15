#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
{ ls /no/such_q 2>&1 >out.txt; } 2>err.txt
echo "out:[$(cat out.txt)]"
echo "err-lines:$(wc -l < err.txt | tr -d ' ')"
cd /; rm -rf "$d"
