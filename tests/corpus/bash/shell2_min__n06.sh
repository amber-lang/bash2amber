#!/bin/bash
shopt -s extglob
touch x.c x.h
for f in *.@(c|h); do echo "src: $f"; done
