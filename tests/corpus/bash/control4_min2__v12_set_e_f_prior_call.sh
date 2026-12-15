#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; echo "check $1 passed"; }
check 5
check 0
echo unreached
