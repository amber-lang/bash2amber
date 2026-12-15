#!/bin/bash
f() { echo "last=${!#} count=$#"; }
f one two "three four"
args=(a b c)
echo "${args[${#args[@]}-1]}"
