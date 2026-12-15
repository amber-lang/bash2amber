#!/bin/bash
for opt in "" "x" "" "y"; do
  [ -z "$opt" ] && val=default || val="got-$opt"
  case $val in
    default) echo "using default" ;;
    *) echo "value: $val" ;;
  esac
done
echo "last val=$val"
