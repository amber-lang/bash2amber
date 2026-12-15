#!/bin/bash
total=0
count=0
last=""
bump() {
  total=$((total + $1))
  count=$((count + 1))
  last="item$1"
}
for n in 3 4 5; do
  bump "$n"
  echo "after $n: total=$total count=$count last=$last"
done
for n in 10 20; do bump $n; done
echo "final $total $count $last"
