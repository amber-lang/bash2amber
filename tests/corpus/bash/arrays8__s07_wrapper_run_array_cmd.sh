#!/bin/bash
run() { "$@"; }
cmd=(env GREETING="hi there")
cmd+=(sh -c 'echo "$GREETING from ${0##*/}"' tool)
run "${cmd[@]}"
args=(-n hello)
echo "${args[@]}"
echo "after"
