#!/bin/bash
show() { local i=0; for a in "$@"; do echo "$((i++)): <$a>"; done; }
verbose=1
name="my file"
opts=()
if [ "$verbose" -eq 1 ]; then opts+=(-v); fi
opts+=(--name="$name")
[ -n "" ] && opts+=(--never)
opts+=(-- "x y")
show "${opts[@]}"
echo "n=${#opts[@]}"
