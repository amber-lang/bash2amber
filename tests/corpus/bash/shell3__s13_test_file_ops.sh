#!/bin/bash
touch empty.txt
echo hi > full.txt
mkdir d
[ -f empty.txt ] && echo "f1"
[ -s empty.txt ] || echo "empty"
[ -s full.txt ] && echo "nonempty"
[ -d d ] && echo "d1"
[ -e missing ] || echo "missing"
if test -x /bin/sh; then echo "exec"; fi
[[ -f full.txt && ! -d full.txt ]] && echo "regular"
