#!/bin/bash
set -u
args=()
for a in ${args[@]+"${args[@]}"}; do echo "arg: $a"; done
args+=(x y)
for a in ${args[@]+"${args[@]}"}; do echo "arg: $a"; done
echo "n=${#args[@]}"
