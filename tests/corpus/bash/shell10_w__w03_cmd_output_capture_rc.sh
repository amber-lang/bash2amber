#!/bin/bash
out=$(ls /no/such/dir_qq 2>&1)
rc=$?
echo "rc=$rc"
echo "has msg: $([[ $out == *"No such"* ]] && echo yes || echo no)"
if ! res=$(grep -c x /dev/null 2>/dev/null); then echo "grep failed"; fi
echo "res=[$res]"
