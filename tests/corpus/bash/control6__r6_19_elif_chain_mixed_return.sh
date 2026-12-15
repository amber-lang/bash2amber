#!/bin/bash
grade() {
  local score=$1 letter
  if (( score >= 90 )); then letter=A
  elif (( score >= 80 )); then letter=B
  elif [[ -z $score ]]; then return 5
  elif (( score >= 70 )); then letter=C
  else letter=F; fi
  echo "$letter"
}
for s in 95 81 70 12; do
  grade "$s"
done
grade ""
echo "rc=$?"
