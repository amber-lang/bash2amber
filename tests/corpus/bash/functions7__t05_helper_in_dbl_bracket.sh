#!/bin/bash
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}
for v in "  abc  " "x" "  "; do
  if [[ $(trim "$v") == abc ]]; then
    echo "match: [$v]"
  elif [[ -n $(trim "$v") ]]; then
    echo "other: [$v]"
  else
    echo "blank"
  fi
done
