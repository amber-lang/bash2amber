#!/bin/bash
set -e
check() { [ "$1" -gt 2 ]; }
check 0 || echo "or"
check 0
echo unreached
