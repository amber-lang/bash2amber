#!/bin/bash
MY_ALPHA=1; MY_BETA=2; OTHER=3
echo "${!MY_*}"
arr=(one "two words")
echo "${arr[*]@Q}"
v="hello"
echo "${v@U} ${v@u} ${v^}"
declare -p v | sed 's/declare -- //'
