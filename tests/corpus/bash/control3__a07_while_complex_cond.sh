#!/bin/bash
i=0; limit=4; flag=yes
while [ $i -lt $limit ] && { [ "$flag" = yes ] || false; } ; do
  i=$((i+1))
  [ $i -eq 3 ] && flag=no
  echo "iter $i flag=$flag"
done
echo "done $i"
