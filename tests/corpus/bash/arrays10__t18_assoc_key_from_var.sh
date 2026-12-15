#!/bin/bash
declare -A stock
item=apple
stock[$item]=3
stock["$item"]=$(( ${stock[$item]} + 2 ))
stock[pear]=0
echo "apple=${stock[apple]} pear=${stock[pear]}"
for k in $(printf '%s\n' "${!stock[@]}" | sort); do echo "key $k"; done
