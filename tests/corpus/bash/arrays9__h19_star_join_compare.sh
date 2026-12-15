#!/bin/bash
arr=(a b)
[ "${arr[*]}" = "a b" ] && echo same
[[ ${arr[1]} == b ]] && echo yes
[ "${#arr[@]}" -eq 2 ] || echo bad
