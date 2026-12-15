#!/bin/bash
set -C
echo first > nc.txt
echo second > nc.txt 2>/dev/null || echo refused
cat nc.txt
