#!/bin/bash
counter=0
more() {
  counter=$((counter + 1))
  [ "$counter" -le 3 ]
}
while more; do
  echo "iter $counter"
done
if ! more; then echo "stopped at $counter"; fi
