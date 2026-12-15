#!/bin/bash
declare -a counts=(0 0 0)
bump() { counts[$1]=$(( counts[$1] + $2 )); }
bump 0 5
bump 2 3
bump 2 4
echo "${counts[@]}"
echo "idx sum: $(( counts[0] + counts[2] ))"
