#!/bin/bash
cd() { echo "fake cd to $1"; }
printf() { echo "fake printf: $*"; }
cd /tmp
printf "%s\n" hi
builtin printf "%s\n" real
