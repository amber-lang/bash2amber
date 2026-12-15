#!/bin/bash
tries=0
status=1
while [ "$status" -ne 0 ] && [ "$tries" -lt 5 ]; do
  tries=$((tries+1))
  case $tries in
    2) status=0 ;;
    *) status=1 ;;
  esac
  echo "try=$tries status=$status"
done
echo "final status=$status tries=$tries"
