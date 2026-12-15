#!/bin/bash
vals=(5 10 15)
let "vals[0] *= 2" "vals[2] -= 1"
echo "${vals[@]}"
idx=1
let vals[idx]++
echo "${vals[1]}"
