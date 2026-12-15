#!/bin/bash
for k in a b; do
  case $k in a) h=1 ;; esac
  echo "h=${h-missing}"
done
