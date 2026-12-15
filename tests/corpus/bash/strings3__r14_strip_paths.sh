#!/bin/bash
p="/usr/local/lib/libfoo.so.1.2"
echo "dir=${p%/*}"
echo "base=${p##*/}"
echo "noext=${p%.so*}"
echo "stem=${p%%.*}"
echo "tail=${p#*local/}"
