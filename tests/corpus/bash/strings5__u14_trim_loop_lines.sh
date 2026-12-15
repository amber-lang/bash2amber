#!/bin/bash
text=$'  one  \n\ttwo\t\n three'
while IFS= read -r line; do
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  echo "<$line>"
done <<< "$text"
