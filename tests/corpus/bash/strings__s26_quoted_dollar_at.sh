#!/bin/bash
set -- "one two" three
echo "args: $*"
echo "count: $#"
for a in "$@"; do echo "[$a]"; done
echo "joined: ${*}x"
