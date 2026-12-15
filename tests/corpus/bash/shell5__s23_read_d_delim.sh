#!/bin/bash
IFS=: read -r -d '' a b c <<< "x:y:z"
echo "a=$a b=$b c=$c"
rec="k1=v1;k2=v2;"
while IFS= read -r -d ';' pair; do
  echo "pair: ${pair%%=*} -> ${pair#*=}"
done <<< "$rec"
