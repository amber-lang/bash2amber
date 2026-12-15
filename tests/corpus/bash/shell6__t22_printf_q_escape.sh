#!/bin/bash
printf '%q\n' "a b" 'c$d' plain
s=$(printf '%q' "x y")
echo "s=$s"
printf '%s\n' "$s"
printf '[%5s][%-5s][%05d]\n' ab cd 42
