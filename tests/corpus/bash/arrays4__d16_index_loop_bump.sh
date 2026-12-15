#!/bin/bash
counts=(0 0 0)
add() { counts[$1]=$(( counts[$1] + 1 )); }
for k in 0 2 2 1 2; do add $k; done
echo "${counts[@]}"
