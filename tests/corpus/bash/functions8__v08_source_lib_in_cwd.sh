#!/bin/bash
cat > lib_strings.sh <<'LIB'
shout() { printf '%s!\n' "${1^^}"; }
pad() { printf '[%-6s]\n' "$1"; }
LIB
. ./lib_strings.sh
shout hey
pad ab
rm -f lib_strings.sh
