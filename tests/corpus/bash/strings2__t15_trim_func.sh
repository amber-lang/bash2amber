#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  echo "$s"
}
t=$(trim "   padded text   ")
echo "[$t]"
for raw in "	tab	" "none" "  "; do
  echo "[$(trim "$raw")]"
done
