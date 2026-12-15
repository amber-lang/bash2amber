#!/bin/bash
printf 'alpha 1\nbeta 2\n' > data.txt
sum_file() {
  local name val total=0
  while read -r name val; do
    echo "row $name"
    total=$((total + val))
  done < "$1"
  echo "total=$total"
}
sum_file data.txt
rm -f data.txt
