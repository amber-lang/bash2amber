#!/bin/bash
echo "lines: $(( $(printf 'a\nb\nc\n' | wc -l) + 1 ))"
n=$(( $(echo 4) * $(echo 5) ))
echo "n=$n"
if (( $(printf 7) > 6 )); then echo "gt6"; fi
