#!/bin/bash
list=""
sep=""
for f in red green "dark blue"; do
  list="$list$sep$f"
  sep=", "
done
echo "$list"
