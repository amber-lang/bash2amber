#!/bin/bash
pick() {
  if [ "$1" = "a" ]; then
    echo "alpha"
    return 0
  fi
  echo "other"
  return 1
}
x=$(pick a)
echo "x=$x"
y=$(pick b)
echo "y=$y status=$?"
