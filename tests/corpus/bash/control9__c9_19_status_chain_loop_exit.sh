#!/bin/bash
fails=0
for step in one two three; do
  case $step in
    two) false ;;
    *) true ;;
  esac || { fails=$((fails+1)); echo "fail at $step"; continue; }
  echo "pass $step"
done
echo "fails=$fails"
exit "$fails"
