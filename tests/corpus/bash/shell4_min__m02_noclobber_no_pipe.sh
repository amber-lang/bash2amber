#!/bin/bash
set -o noclobber
echo first > nc.txt
echo second > nc.txt 2>/dev/null
echo "rc=$?"
cat nc.txt
