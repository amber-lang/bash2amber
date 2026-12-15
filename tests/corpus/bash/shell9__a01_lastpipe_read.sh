#!/bin/bash
shopt -s lastpipe
count=0
printf 'a\nb\nc\n' | while IFS= read -r line; do count=$((count+1)); done
echo "count=$count"
printf 'x y\n' | read first second
echo "first=[$first] second=[$second]"
