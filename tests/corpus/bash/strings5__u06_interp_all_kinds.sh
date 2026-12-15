#!/bin/bash
name=World
arr=(x y z)
declare -A m=([k]=val)
set -- one two
echo "hi $name! ${name:-d} ${#name} ${arr[1]} ${arr[@]} ${m[k]} $1 $# ${name^^}"
echo "end: ${name%ld} ${name/Wor/Ba} ${undefined-fallback} $((2+3)) $(echo sub)"
