#!/bin/bash
fill() { local -n ref=$1; ref=(alpha beta); ref+=(gamma); }
fill mylist
echo "n=${#mylist[@]} last=${mylist[-1]}"
setx() { local -n target=$1; target="$2"; }
setx out_var "hello world"
echo "out=[$out_var]"
