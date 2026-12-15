#!/bin/bash
total=0
while read -r cmd arg; do
  case "$cmd" in
    add) total=$((total + arg)); echo "added $arg" ;;
    sub) total=$((total - arg)) ;;
    show) echo "total=$total" ;;
    quit) echo "bye"; break ;;
    "") continue ;;
    *) echo "unknown: $cmd" ;;
  esac
done <<CMDS
add 5
add 10

sub 3
show
bogus
quit
add 100
CMDS
echo "after loop total=$total"
