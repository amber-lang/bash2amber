#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}
t=$(trim "   hello world  ")
echo "[$t]"
t2=$(trim $'\t x \t')
echo "[$t2]"
