#!/bin/bash
val=3
if [ "$val" -eq 3 ] # compare
then
  # inside
  echo "three"
elif [ "$val" -eq 4 ]
then
  echo "four"
fi
while [ "$val" -gt 0 ] # loop
do
  val=$((val-1))
done
echo "val=$val"
