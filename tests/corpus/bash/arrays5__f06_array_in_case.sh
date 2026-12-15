#!/bin/bash
modes=(start stop)
for m in "${modes[@]}" other; do
  case "${modes[0]}-$m" in
    start-start) echo "s-s";;
    start-*) echo "start then $m";;
    *) echo "none";;
  esac
done
