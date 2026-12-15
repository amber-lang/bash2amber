#!/bin/bash
greet() {
  local who="${1:-world}" suffix="${2:+!}"
  printf 'hi %s%s\n' "$who" "$suffix"
  echo "${3-unset}"
}
x=$(greet)
echo "[$x]"
y=$(greet bob yes)
echo "[$y]"
