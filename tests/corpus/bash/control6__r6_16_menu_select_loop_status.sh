#!/bin/bash
choices=(start stop status exit)
pick=0
run() {
  case "$1" in
    start) echo "starting"; return 0 ;;
    stop) echo "stopping"; return 4 ;;
    status) echo "running=no"; return 0 ;;
    exit) return 9 ;;
    *) echo "bad choice"; return 2 ;;
  esac
}
for c in "${choices[@]}"; do
  run "$c" || echo "run $c -> $?"
  pick=$((pick + 1))
done
run exit
echo "exit status $?, picks $pick"
