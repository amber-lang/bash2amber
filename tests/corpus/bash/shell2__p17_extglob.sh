#!/bin/bash
shopt -s extglob
touch x.c x.h x.o
for f in *.@(c|h); do echo "src: $f"; done
echo "not c: $(ls !(*.c) 2>/dev/null)"
