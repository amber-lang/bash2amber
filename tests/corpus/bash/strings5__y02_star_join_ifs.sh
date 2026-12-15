#!/bin/bash
f() { IFS='|'; echo "$*"; }
f "a b" c
g() { local IFS=-; echo "$*" "$@"; }
g x "y z"
