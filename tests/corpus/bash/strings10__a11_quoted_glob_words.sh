#!/bin/bash
cd "$(mktemp -d)" || exit 1
touch a.txt b.txt
pattern="*.txt"
for f in $pattern; do echo "unquoted: $f"; done
for f in "$pattern"; do echo "quoted: $f"; done
