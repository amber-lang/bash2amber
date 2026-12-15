#!/bin/bash
greet() { echo "hello $1"; }
echo "result: $(greet bob)"
msg="out=$(greet amy)!"
echo "$msg"
