#!/bin/bash
orig=(30 4 100 7)
sorted=($(printf '%s\n' "${orig[@]}" | sort -n))
echo "orig=${orig[*]}"
echo "sorted=${sorted[*]}"
echo "last=${sorted[-1]} count=${#sorted[@]}"
