#!/bin/bash
fmt='%s=%s\n'
pairs=("a 1" "bb 22" "ccc 333")
for p in "${pairs[@]}"; do
    set -- $p
    printf "$fmt" "$1" "$2"
done
printf "$fmt" "k" "v with % sign"
