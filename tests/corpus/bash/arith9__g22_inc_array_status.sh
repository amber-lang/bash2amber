#!/bin/bash
declare -a hits
hits[0]=0; hits[2]=5
idx=2
(( hits[idx]++ ))
(( hits[1] += hits[2] * 2 ))
echo "${hits[*]}"
echo "st=$?"
(( hits[7] = 3 )) ; echo "${#hits[@]} ${hits[7]}"
