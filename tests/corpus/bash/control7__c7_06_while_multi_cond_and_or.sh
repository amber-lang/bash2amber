#!/bin/bash
i=0
j=10
stop=
force=1
while [ "$i" -lt 5 ] && [ -z "$stop" ] || [ "$force" = 1 ] && [ "$j" -gt 7 ]; do
  i=$((i + 1))
  j=$((j - 1))
  if [ "$i" -eq 3 ]; then stop=yes; fi
  echo "i=$i j=$j stop=$stop"
  if [ "$i" -gt 6 ]; then break; fi
done
echo "end i=$i j=$j"
