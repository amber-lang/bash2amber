#!/bin/bash
declare -i acc
acc=0
for w in 3 5 7; do acc+=w; done
echo "acc=$acc"
declare -ia vals=(1 2 3)
vals[1]+=40
echo "${vals[1]} ${vals[@]}"
