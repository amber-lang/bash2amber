#!/bin/bash
check() { return $(( $1 > 5 ? 0 : 1 )); }
for v in 3 9; do
  if check "$v"; then echo "$v ok"; else echo "$v small"; fi
done
echo "rc=$(( $? + 10 ))"
