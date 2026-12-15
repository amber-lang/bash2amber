#!/bin/bash
v="x y"
list=(start)
list+=("a b" "c" "$v" d)
list+=("$v" $v)
echo "${#list[@]}"
printf '<%s>\n' "${list[@]}"
