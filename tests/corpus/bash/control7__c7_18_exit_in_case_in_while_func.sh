#!/bin/bash
process() {
  local n=0
  while true; do
    n=$((n + 1))
    case $n in
      1|2) echo "step $n" ;;
      3) false; echo "pipeline status $?" ;;
      4) return $((n * 10)) ;;
    esac
  done
}
process
echo "returned $?"
exit 5
