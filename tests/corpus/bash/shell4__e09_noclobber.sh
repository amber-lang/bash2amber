#!/bin/bash
set -o noclobber
echo first > nc.txt
echo second > nc.txt 2>/dev/null
echo "rc=$?"
echo third >| nc.txt
cat nc.txt
set +o noclobber
echo fourth > nc.txt
cat nc.txt
