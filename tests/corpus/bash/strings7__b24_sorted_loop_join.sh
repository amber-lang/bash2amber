#!/bin/bash
list="delta alpha charlie bravo"
sorted_str=""
for w in $(printf '%s ' $list | tr ' ' '\n' | sort); do
    sorted_str+="${sorted_str:+, }$w"
done
echo "$sorted_str"
