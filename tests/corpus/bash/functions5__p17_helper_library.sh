#!/bin/bash
trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  printf '%s' "$s"
}
upper() { printf '%s' "$1" | tr '[:lower:]' '[:upper:]'; }
join() {
  local sep=$1; shift
  local out="" first=1 item
  for item in "$@"; do
    if (( first )); then out=$item; first=0; else out+="$sep$item"; fi
  done
  printf '%s' "$out"
}
name=$(trim "   alice smith  ")
echo "[$(upper "$name")]"
echo "[$(join ', ' "$name" bob "$(trim ' carol ')")]"
echo "[$(join '-')]"
