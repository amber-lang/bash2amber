#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo "yes1"; else echo "no1"; fi
if check 3; then echo "yes3"; fi
check 5 && echo "and-ok"
check 0 || echo "or-caught"
echo "tail"
check 0
echo "unreached"
