#!/bin/bash
log="ERROR disk
INFO ok
ERROR net
WARN slow"
n=$(grep -c '^ERROR' <<< "$log")
echo "errors=$n"
if grep -q WARN <<< "$log"; then echo "has warn"; fi
grep -v INFO <<< "$log" | while read -r l; do echo "kept: $l"; done
