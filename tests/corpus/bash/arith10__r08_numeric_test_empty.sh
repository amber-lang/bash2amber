#!/bin/bash
n=""
if [ -z "$n" ] || [ "$n" -gt 3 ]; then echo "empty or big"; fi
n=5
if [ -n "$n" ] && [ "$n" -gt 3 ]; then echo "big $n"; fi
[ "$n" -eq 5 ] && [ "$n" -ne 6 ] && echo "five"
