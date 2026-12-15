#!/bin/bash
for n in 1 2 3 4 5 6 7 8; do
  case $((n % 4)) in
    0)
      if [ "$n" -gt 6 ]; then
        echo "big zero $n"
        break
      else
        echo "zero $n"
      fi
      ;;
    1|3)
      if [ $((n % 2)) -eq 1 ]; then
        echo "odd $n"
      fi
      ;;
    *)
      echo "two-ish $n"
      ;;
  esac
done
echo "stopped at $n"
