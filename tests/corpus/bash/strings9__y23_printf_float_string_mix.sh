#!/bin/bash
v=$(printf '%5.2f|%-6s|%+d' 3.14159 ok 7)
echo "$v"
printf '%s\n' "${v//|/ }"
