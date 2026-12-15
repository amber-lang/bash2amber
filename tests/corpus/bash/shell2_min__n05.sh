#!/bin/bash
shopt -s extglob
for f in *.@(c|h); do echo "src: $f"; done
echo done
