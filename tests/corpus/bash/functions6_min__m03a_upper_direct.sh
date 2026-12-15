#!/bin/bash
upper() { printf -v "$2" '%s' "${1^^}"; }
upper "hello" out
echo "$out"
