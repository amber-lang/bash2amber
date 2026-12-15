#!/bin/bash
verbose=0; names=()
while [ $# -gt 0 ]; do
  case $1 in
    -v) verbose=1 ;;
    -n) shift; names+=("$1") ;;
    --) shift; break ;;
    -*) echo "unknown $1" ;;
    *) names+=("$1") ;;
  esac
  shift
done
echo "verbose=$verbose names=${names[*]} rest=$*"
