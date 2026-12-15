#!/bin/bash
f() { return 1; }
while ! f; do
  echo "in loop"
  break
done
echo end
