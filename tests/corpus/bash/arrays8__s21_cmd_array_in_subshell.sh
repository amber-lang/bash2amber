#!/bin/bash
cmd=(printf '%s-%s\n')
pair=(one two)
out=$("${cmd[@]}" "${pair[@]}")
echo "got: $out"
lines=($("${cmd[@]}" a b c d))
echo "n=${#lines[@]} last=${lines[${#lines[@]}-1]}"
