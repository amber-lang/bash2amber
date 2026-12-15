#!/bin/bash
a=3; b=7
if [ $a -gt 1 ]; then
  if [ $b -gt 5 ]; then
    echo "both"
    if [ $a -eq 3 ]; then echo "deep"; fi
  else
    echo "only a"
  fi
fi
