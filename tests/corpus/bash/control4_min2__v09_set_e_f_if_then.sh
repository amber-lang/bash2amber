#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
if check 1; then echo "yes1"; fi
check 0
echo unreached
