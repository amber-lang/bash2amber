#!/bin/bash
is_pal() {
  local s=${1//[^[:alnum:]]/}
  s=${s,,}
  local n=${#s} i
  for (( i=0; i<n/2; i++ )); do
    if [[ ${s:i:1} != "${s:n-1-i:1}" ]]; then
      return 1
    fi
  done
  return 0
}
for p in "A man, a plan, a canal: Panama" "Bash" "racecar" "ab-ba" ""; do
  if is_pal "$p"; then echo "yes: '$p'"; else echo "no: '$p'"; fi
done
