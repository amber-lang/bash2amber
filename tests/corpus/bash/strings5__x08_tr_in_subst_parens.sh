#!/bin/bash
up=$(echo "mixed Case (text)" | tr '[:lower:]' '[:upper:]')
echo "$up"
x=$(echo "a-b_c" | tr -d '_-')
echo "$x"
echo "$(echo "$x" | tr 'a-c' 'A-C')"
