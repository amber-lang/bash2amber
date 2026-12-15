#!/bin/bash
shopt -s extglob
for f in *.@(c|h); do echo "src: $f"; done
echo "x" >/dev/null
