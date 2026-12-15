#!/bin/bash
find_first() {
  local needle=$1; shift
  local i=0 x
  for x in "$@"; do
    i=$((i + 1))
    if [[ $x == "$needle"* ]]; then
      echo "$i:$x"
      return 0
    fi
  done
  return 1
}
hit=$(find_first ap apple banana apricot) && echo "hit $hit"
miss=$(find_first zz apple) || echo "miss rc=$?"
echo "miss=[$miss]"
