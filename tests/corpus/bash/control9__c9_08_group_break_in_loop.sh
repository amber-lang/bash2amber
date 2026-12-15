#!/bin/bash
for i in 1 2 3 4; do
  { echo "try $i"; [ "$i" = 3 ] && break; } 
  echo "after $i"
done
echo done
