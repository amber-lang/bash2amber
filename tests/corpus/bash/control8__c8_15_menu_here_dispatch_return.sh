#!/bin/bash
handle() {
  case $1 in
    start|go) echo "starting"; return 0 ;;
    stop) echo "stopping"; return 3 ;;
    *) echo "bad $1"; return 1 ;;
  esac
}
for opt in start stop zap; do
  handle "$opt" || echo "status for $opt was $?"
done
handle stop; rc=$?
echo "rc=$rc"
