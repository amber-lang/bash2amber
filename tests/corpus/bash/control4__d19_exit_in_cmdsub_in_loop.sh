#!/bin/bash
for i in 1 2 3; do
  v=$(if [ $i -eq 2 ]; then exit 5; fi; echo "v$i")
  echo "i=$i st=$? v=$v"
done
echo "end"
