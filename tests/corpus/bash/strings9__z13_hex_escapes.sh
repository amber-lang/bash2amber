#!/bin/bash
s=$'\x41\x42\x43'
echo "$s"
printf '%s\n' $'\x7e' $'a\x20b'
echo "len=${#s}"
