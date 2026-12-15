#!/bin/bash
printf() { echo "custom printf: $*"; }
printf "hello %s" world
echo "still echo"
cd() { echo "cd is $1"; }
cd /tmp
unset -f printf
printf "%s\n" "back to builtin"
