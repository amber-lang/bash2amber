#!/bin/bash
set -- "a b" c "d  e"
echo "args: $*"
echo "count: $#"
for x in "$@"; do echo "<$x>"; done
echo "joined: ${*}|${@:2}|${@:1:1}"
