#!/bin/bash
t=$'  a \t b\n  '
u=${t//[[:space:]]/}
echo "[$u]"
v=${t#"${t%%[![:space:]]*}"}
v=${v%"${v##*[![:space:]]}"}
echo "[$v]"
