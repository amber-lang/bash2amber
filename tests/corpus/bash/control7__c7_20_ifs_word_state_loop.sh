#!/bin/bash
line="set width 10 ; set height 20 ; bogus ; set depth 3"
w=0
IFS=';'
for cmd in $line; do
  IFS=' '
  set -- $cmd
  cmd_name=$1
  if [ "$cmd_name" = set ] && [ -n "$2" ]; then
    case $2 in
      width) w=$3 ;;
      height) h=$3 ;;
      *) echo "unknown key $2" ;;
    esac
  elif [ "$cmd_name" != set ]; then
    echo "not a set: $cmd_name"
    continue
  fi
  echo "after $2: w=$w h=${h:-unset}"
  IFS=';'
done
echo "w=$w h=$h"
