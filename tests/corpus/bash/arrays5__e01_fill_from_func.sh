#!/bin/bash
list_files() {
  printf '%s\n' alpha beta "gamma delta" epsilon
}
lines=()
while IFS= read -r l; do
  lines+=("$l")
done < <(list_files)
echo "count=${#lines[@]}"
for x in "${lines[@]}"; do echo "[$x]"; done
