#!/bin/bash
printf '%s\n' 'C:\new\tab' 'a\\b' > in.txt
res=()
while IFS= read -r line; do
    res+=("[$line]")
done < in.txt
echo "${res[*]}"
echo "${#res[0]} ${res[1]}"
