#!/bin/bash
v=(a b c d)
unset 'v[1]'
for i in "${!v[@]}"; do echo "$i=${v[i]}"; done
v+=(e)
echo "${#v[@]} ${v[-1]}"
