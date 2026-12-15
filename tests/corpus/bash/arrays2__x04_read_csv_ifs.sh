#!/bin/bash
line="red,green,blue,yellow"
IFS=, read -ra colors <<< "$line"
echo "count ${#colors[@]}"
echo "second: ${colors[1]}"
printf '%s\n' "${colors[@]}" | sort
