#!/bin/bash
a="hello"
b="$a world"
c=$b
d="[$c]"
e=${d//o/0}
echo "$e"
printf '%s\n' "$c" "$d"
