#!/bin/bash
set -- a b c d
while [ $# -gt 0 ]; do
  case $1 in
    b) shift; echo "skipped-after-b $1" ;;
    d) break ;;
  esac
  echo "arg $1 rest=$#"
  shift
done
echo "left: $*"
