#!/bin/bash
grade() {
  local n=$1
  if (( n >= 90 )); then
    echo A
  elif (( n >= 80 )); then
    echo B
  elif (( n >= 70 )); then
    return 3
  else
    echo F
    return 9
  fi
}
for s in 95 85 75 10; do
  g=$(grade $s)
  echo "score $s grade=[$g] rc=$?"
done
grade 75; echo "rc75=$?"
