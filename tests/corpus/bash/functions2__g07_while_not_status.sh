#!/bin/bash
n=0
ready() {
  n=$((n + 1))
  [ "$n" -ge 3 ]
}
while ! ready; do
  echo "not yet n=$n"
done
echo "ready at n=$n"
