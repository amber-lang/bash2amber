#!/bin/bash
for i in {1..5}; do
  printf '%s ' "$i"
done
echo
for c in {a..d}; do echo -n "$c"; done
echo
for x in {x,y,z}; do echo "item-$x"; done
