#!/bin/bash
first_long() {
  while IFS= read -r line; do
    if [ "${#line}" -ge 4 ]; then
      printf '%s\n' "$line"
      return 0
    fi
  done
  return 1
}
first_long <<'DATA'
ab
abc
abcdef
xyz
DATA
echo "rc1=$?"
first_long <<'DATA'
a
bb
DATA
echo "rc2=$?"
