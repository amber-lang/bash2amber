#!/bin/bash
csv_field() {
  local IFS=,
  set -- $1
  echo "${!2}"
}
row="name,age,city"
csv_field "$row" 3
x=$(csv_field "a,b,c" 1)
echo "got $x"
