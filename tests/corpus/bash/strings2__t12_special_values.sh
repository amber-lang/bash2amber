#!/bin/bash
a='{braces}'
b='dollar $HOME'
c='back\slash'
d='star * and ?'
e='tilde ~ and "dq" and '"'"'sq'"'"
echo "$a"
echo "$b"
echo "$c"
echo "$d"
echo "$e"
echo $d
printf '%s\n' "$a" "$b" "$c" "$d" "$e"
