#!/bin/bash
pick() { [[ $1 ]] && echo "$2" || echo "$3"; }
x=$(pick "" yes no)
y=$(pick "set" yes no)
echo "$x $y"
