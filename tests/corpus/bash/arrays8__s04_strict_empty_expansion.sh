#!/bin/bash
set -u
items=()
count=0
for it in ${items[@]+"${items[@]}"}; do count=$((count + 1)); done
echo "count=$count"
extra=(-q)
printf '[%s]\n' ${extra[@]+"${extra[@]}"} ${items[@]+"${items[@]}"} end
echo "len=${#items[@]}"
