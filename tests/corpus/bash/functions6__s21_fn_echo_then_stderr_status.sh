#!/bin/bash
fetch() {
  if [[ "$1" == bad ]]; then
    echo "fail: $1" >&2
    return 3
  fi
  echo "data:$1"
}
out=$(fetch good); echo "got $out rc=$?"
out=$(fetch bad 2>/dev/null); echo "got '$out' rc=$?"
fetch bad
echo "last rc=$?"
