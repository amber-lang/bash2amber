#!/bin/bash
pass() { return 0; }
fail() { return 1; }
for t in pass fail pass; do
  $t && echo "$t yes" || echo "$t no"
done
fail; r=$?
pass && fail || echo "rc=$? r=$r"
