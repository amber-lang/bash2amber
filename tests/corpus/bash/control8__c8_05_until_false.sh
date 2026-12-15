#!/bin/bash
i=0
until false; do
  i=$((i+1))
  case $i in
    2) continue ;;
    4) echo "four"; break ;;
  esac
  echo "i=$i"
done
echo "after $i"
