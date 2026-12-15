#!/bin/bash
show() { printf '<%s>' "$@"; echo; }
args=("a b" "" "c")
show "${args[@]}"
show ${args[@]}
show "${args[*]}"
