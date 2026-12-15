#!/bin/bash
if [ "$(printf 'abc' | wc -c)" -gt 2 ]; then echo "long"; fi
if (( $(printf '7\n' | head -1) > 5 )); then echo "big"; fi
limit=$(echo 3)
for i in $(seq 1 "$limit"); do echo "i=$i"; done
