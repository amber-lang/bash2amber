#!/bin/bash
get_count() { echo 7; }
n=$(get_count)
echo $((n * 6))
echo "$(( $(get_count) + 1 ))"
if (( $(get_count) > 5 )); then echo big; fi
