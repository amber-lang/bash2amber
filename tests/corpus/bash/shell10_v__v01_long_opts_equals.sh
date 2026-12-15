#!/bin/bash
set -- --name=bob --verbose -- --literal extra
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name=*) name="${1#*=}" ;;
    --verbose) verbose=1 ;;
    --) shift; break ;;
    *) echo "unknown $1" ;;
  esac
  shift
done
echo "name=$name verbose=$verbose rest=$*"
