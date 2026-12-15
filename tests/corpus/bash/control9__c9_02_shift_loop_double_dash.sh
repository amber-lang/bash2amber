#!/bin/bash
verbose=0
while [ $# -gt 0 ]; do
  case "$1" in
    -v) verbose=1 ;;
    --) shift; break ;;
    -*) echo "unknown $1" ;;
    *) echo "arg $1" ;;
  esac
  shift
done
echo "verbose=$verbose rest=$#"
for r; do echo "r:$r"; done
