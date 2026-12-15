#!/bin/bash
f() { return 0; }
while ! f; do
  echo "should not run"
  break
done
echo end
