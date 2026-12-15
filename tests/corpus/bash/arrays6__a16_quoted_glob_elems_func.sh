#!/bin/bash
kept=()
keep_all() {
  for item; do
    kept+=("$item")
  done
}
files=("*.txt" "my file" "[x]")
keep_all "${files[@]}"
printf '%s\n' "${kept[@]}"
echo "n=${#kept[@]}"
