#!/bin/bash
read a b rest <<< "x    y   z  w  "
echo "a=[$a] b=[$b] rest=[$rest]"
IFS=, read -ra parts <<< "p,,q,r,"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do printf '<%s>' "$p"; done; echo
echo "last=${parts[-1]}"
