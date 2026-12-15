#!/bin/bash
i=0; stop=""
until [ $i -ge 10 ] || [ -n "$stop" ] && [ $i -gt 0 ]; do
  i=$((i+1))
  if [ $i -eq 4 ]; then stop=yes; fi
  echo "i=$i"
done
echo "final i=$i stop=$stop"
