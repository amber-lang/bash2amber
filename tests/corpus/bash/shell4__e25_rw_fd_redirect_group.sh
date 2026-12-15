#!/bin/bash
{ read -r a; read -r b; echo "a=$a b=$b"; } < <(printf 'one\ntwo\n')
exec 4< <(printf 'p\nq\n')
read -r x <&4
echo "x=$x"
exec 4<&-
