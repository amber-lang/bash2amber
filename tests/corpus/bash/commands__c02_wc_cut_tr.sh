#!/bin/bash
line="alpha:beta:gamma:delta"
echo "$line" | cut -d: -f2 | tr a-z A-Z
echo "$line" | tr ':' '\n' | wc -l | tr -d ' '
echo "$line" | cut -d: -f1,3
