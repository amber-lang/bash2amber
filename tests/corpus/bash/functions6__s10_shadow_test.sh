#!/bin/bash
test() { echo "my test $*"; return 0; }
test -f /nonexistent
echo "rc=$?"
[ 1 -eq 2 ]
echo "bracket rc=$?"
