#!/bin/bash
upper() { printf -v "$2" '%s' "${1^^}"; }
wrap() { local tmp; upper "$1" tmp; printf -v "$2" '[%s]' "$tmp"; }
wrap "hello" out
echo "$out"
