#!/bin/bash
extra="p q"
list=()
list+=($extra "r s")
list+=(t)
echo "count=${#list[@]}"
for e in "${list[@]}"; do echo "[$e]"; done
