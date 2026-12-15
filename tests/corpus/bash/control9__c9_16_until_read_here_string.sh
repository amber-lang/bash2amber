#!/bin/bash
line=""
until [[ $line == done ]]; do
  read -r line <<< "tok_${RANDOM_FIXED:-x}"
  echo "got $line"
  line=done
done
read -r a b <<< "left right"
echo "$b $a"
