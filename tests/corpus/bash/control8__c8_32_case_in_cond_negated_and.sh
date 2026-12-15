#!/bin/bash
check() {
  case $1 in
    yes|y) return 0 ;;
    *) return 1 ;;
  esac
}
for w in yes no y maybe; do
  if ! check "$w" && [ "$w" != maybe ]; then
    echo "$w rejected"
  elif check "$w"; then
    echo "$w accepted"
  else
    echo "$w unsure"
  fi
done
