#!/bin/bash
s=$'\x41\x42\103\t|\e[0m|'
printf '%s\n' "$s" | od -An -c | tr -s ' '
echo $'bell\a' | wc -c
printf '%s\n' $'it\'s' "a\\b"
