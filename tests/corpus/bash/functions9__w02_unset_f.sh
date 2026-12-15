#!/bin/bash
greet() { echo "hello $1"; }
greet one
unset -f greet
if greet two 2>/dev/null; then echo "still there"; else echo "gone"; fi
greet() { echo "redefined $1"; }
greet three
