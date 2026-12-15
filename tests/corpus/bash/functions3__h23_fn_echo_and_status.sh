#!/bin/bash
validate() {
  if [[ -z "$1" ]]; then
    echo "error: empty" >&2
    return 2
  fi
  echo "ok:$1"
}
for v in "" hi; do
  res=$(validate "$v" 2>&1)
  echo "res=$res code=$?"
done
validate "" 2>/dev/null; echo "code=$?"
