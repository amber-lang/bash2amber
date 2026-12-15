#!/bin/bash
while ! grep -q zzz /dev/null; do
  echo "in loop"
  break
done
echo end
