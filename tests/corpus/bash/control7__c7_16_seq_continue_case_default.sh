#!/bin/bash
total=0
for i in $(seq 0 9); do
  case $i in
    0|5) continue ;;
    7) echo "seven"; break ;;
    *) total=$((total + i)) ;;
  esac
  echo "i=$i total=$total"
done
echo "final total=$total"
exit $((total % 256))
