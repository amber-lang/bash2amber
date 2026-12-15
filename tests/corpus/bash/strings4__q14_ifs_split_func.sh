#!/bin/bash
split_on() {
  local IFS="$1"
  local -a parts
  read -ra parts <<< "$2"
  local p
  for p in "${parts[@]}"; do echo "<$p>"; done
}
split_on ":" "a:b::c"
split_on "," "x,y"
echo "after: [${IFS@Q}]"
