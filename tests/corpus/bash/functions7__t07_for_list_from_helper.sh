#!/bin/bash
words() {
  local IFS=,
  echo $1
}
for w in $(words "x,y,z") tail; do
  echo "w=$w"
done
