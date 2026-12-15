#!/bin/bash
show() { local IFS=-; echo "star: $*"; echo "at: $*" ; }
show a b c
set -- "x y" z
IFS=:
echo "$*"
echo "$@"
