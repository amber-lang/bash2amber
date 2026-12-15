#!/bin/bash
words=(strawberry kiwi)
for w in "${words[@]}"; do
  echo "${w:0:3}|${w: -2}|${#w}"
done
echo "${words[@]:1}"
