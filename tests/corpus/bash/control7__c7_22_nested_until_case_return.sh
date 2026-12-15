#!/bin/bash
check() {
  local v=$1
  until [ "$v" -le 1 ]; do
    case $((v % 2)) in
      0) v=$((v / 2)) ;;
      1) v=$((3 * v + 1)) ;;
    esac
    if [ "$v" -eq 4 ]; then
      return 7
    fi
  done
  return 0
}
for s in 2 3 6 8; do
  check $s
  echo "s=$s rc=$?"
done
