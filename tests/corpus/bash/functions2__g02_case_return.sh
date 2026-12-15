#!/bin/bash
kind() {
  case "$1" in
    *.txt) echo "text"; return 0 ;;
    *.sh)  echo "script"; return 0 ;;
    [0-9]*) echo "numeric" ;;
    *) echo "unknown"; return 2 ;;
  esac
}
for f in notes.txt run.sh 42x data.bin; do
  k=$(kind "$f"); rc=$?
  echo "$f -> $k ($rc)"
done
