#!/bin/bash
files=(-l -a -d)
args=("one two" "three")
printf '[%s]\n' "${args[@]}"
printf '<%s>' "${files[@]}"; echo
printf '%s|' "${#files[@]}" "${args[0]}"; echo
