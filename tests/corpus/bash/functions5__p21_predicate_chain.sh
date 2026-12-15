#!/bin/bash
is_num() { [[ $1 =~ ^-?[0-9]+$ ]]; }
is_pos() { (( $1 > 0 )); }
for x in 4 -2 zz; do
  is_num "$x" && is_pos "$x" && echo "$x positive" || echo "$x not positive"
done
check_all() {
  local v
  for v in "$@"; do
    is_num "$v" || { echo "bad: $v"; return 1; }
  done
  echo "all good"
}
check_all 1 2 3; echo "rc=$?"
check_all 1 x 3; echo "rc=$?"
