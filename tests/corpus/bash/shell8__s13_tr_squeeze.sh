#!/bin/bash
s="  too    many   spaces  here "
echo "[$(printf '%s' "$s" | tr -s ' ')]"
printf 'aabbccdd\n' | tr -s 'a-c'
printf 'hello world\n' | tr 'a-z' 'A-Z' | tr -d 'O'
printf 'x\t\ty\n' | tr -s '\t' ' '
