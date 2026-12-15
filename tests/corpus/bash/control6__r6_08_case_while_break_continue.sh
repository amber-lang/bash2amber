#!/bin/bash
i=0
while true; do
  i=$((i + 1))
  case $i in
    1|3) continue ;;
    2) echo "two" ;;
    5) echo "five then stop"; break ;;
    *) echo "other $i" ;;
  esac
  echo "end-iter $i"
done
echo "i=$i"
