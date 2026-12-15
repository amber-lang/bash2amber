#!/bin/bash
data="alpha beta
gamma"
for k in 1 2; do
  read -r first rest <<< "$data"
  echo "$k: first=$first rest=$rest"
done
x="with spaces  and tabs"
read -r a b c <<< "$x"
echo "a=$a b=$b c=${c:-empty}"
