#!/bin/bash
line="alice:x:1001:admin,staff"
echo "$line" | cut -d: -f1,3 | tr ':' '='
echo "$line" | tr -d ':,' | wc -c
echo "HELLO" | tr 'A-Z' 'a-z'
