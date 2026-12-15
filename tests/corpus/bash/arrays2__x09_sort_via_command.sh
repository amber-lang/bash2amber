#!/bin/bash
names=(delta alpha charlie bravo)
sorted=($(printf '%s\n' "${names[@]}" | sort))
echo "first=${sorted[0]} last=${sorted[${#sorted[@]}-1]}"
echo "${sorted[*]}"
