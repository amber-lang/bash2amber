#!/bin/bash
items=(one two three)
(
  IFS=', '
  echo "joined: ${items[*]}"
)
IFS=-
echo "after: ${items[*]}"
unset IFS
echo "reset: ${items[*]}"
