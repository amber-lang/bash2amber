#!/bin/bash
cmp() {
  local a="$1" b="$2"
  if [[ "$a" < "$b" ]]; then
    echo "$a < $b"
  elif [[ "$a" > "$b" ]]; then
    echo "$a > $b"
  else
    echo "$a == $b"
  fi
}
cmp apple banana
cmp zebra ant
cmp same same
cmp "" x
cmp B a
