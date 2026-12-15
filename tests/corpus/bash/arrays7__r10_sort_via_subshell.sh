#!/bin/bash
IFS=' ' read -ra parts <<< "30 4 100 12"
sorted=($(printf '%s\n' "${parts[@]}" | sort -n))
echo "${sorted[*]}"
echo "first=${sorted[0]} last=${sorted[-1]}"
rsorted=($(printf '%s\n' "${parts[@]}" | sort -rn))
echo "${rsorted[*]:0:2}"
