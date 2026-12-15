#!/bin/bash
declare -A m
m["a b"]=1
m[x,y]=2
m[k]=
for k in "a b" x,y k; do echo "<$k>=${m[$k]}"; done
echo "count ${#m[@]}"
