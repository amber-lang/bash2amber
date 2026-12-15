#!/bin/bash
D=$(mktemp -d)
cd "$D"
touch b.txt a.txt c.log
ls() { command ls -1 "$@"; }
ls
echo "---"
ls *.txt
