#!/bin/bash
read -r -a parts <<< "one two  three"
echo "${#parts[@]}"
printf '<%s>\n' "${parts[@]}"
