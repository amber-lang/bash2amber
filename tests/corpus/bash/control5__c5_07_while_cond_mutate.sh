#!/bin/bash
n=5
while [ "$n" -gt 0 ] && n=$((n - 2)); do
  echo "n now $n"
done
echo "end n=$n"
q=3
while (( q-- > 0 )); do echo "q=$q"; done
echo "after q=$q"
