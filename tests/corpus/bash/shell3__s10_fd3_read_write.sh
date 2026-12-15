#!/bin/bash
printf 'x1\nx2\nx3\n' > src.txt
exec 3<src.txt
read -r a <&3
read -r b <&3
echo "a=$a b=$b"
exec 3<&-
exec 4>result.txt
echo "to fd4" >&4
exec 4>&-
cat result.txt
