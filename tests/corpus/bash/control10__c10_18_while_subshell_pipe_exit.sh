#!/bin/bash
found=none
printf 'x\ny\nz\n' | while read -r v; do
  [ "$v" = y ] && { echo "found $v"; exit 5; }
done
echo "pipe rc=$?"
printf 'x\ny\n' | { while read -r v; do [ "$v" = y ] && found=$v; done; echo "in group $found"; }
echo "outer found=$found"
