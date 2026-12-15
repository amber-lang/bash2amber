#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo first &> all.log
echo second &>> all.log
ls /no/such_dir_q &>> all.log
echo "lines=$(wc -l < all.log | tr -d ' ')"
grep -c second all.log
cd /; rm -rf "$d"
