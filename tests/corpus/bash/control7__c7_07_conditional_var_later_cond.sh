#!/bin/bash
for mode in fast slow none; do
  case $mode in
    fast) limit=3 ;;
    slow) limit=1 ;;
  esac
  if [ -n "${limit+set}" ] && [ "$limit" -gt 2 ]; then
    echo "$mode: limit set and large ($limit)"
  elif [ -n "${limit+set}" ]; then
    echo "$mode: limit set small ($limit)"
  else
    echo "$mode: no limit"
  fi
  unset limit
done
