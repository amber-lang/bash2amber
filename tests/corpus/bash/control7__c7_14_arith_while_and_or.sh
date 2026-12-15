#!/bin/bash
i=0; j=0
while (( i < 10 && j < 4 || i == 0 )); do
  (( i += 2 ))
  if (( i % 3 == 0 )) || (( i > 7 )); then
    (( j++ ))
  fi
  echo "i=$i j=$j"
done
echo "done i=$i j=$j"
