#!/bin/bash
shopt -s nullglob
files=(*.nothere)
echo "count=${#files[@]}"
for f in *.zzz; do echo "never $f"; done
echo done
