#!/bin/bash
f=$(mktemp -d)/x.txt
[ -f "$f" ] && echo "exists" || echo "missing"
touch "$f"
[ -f "$f" ] && echo "exists" || echo "missing"
[ -s "$f" ] || echo "zero-size"
[ -d "$f" ] && echo dir || { echo "not dir"; rm -f "$f"; }
[ -e "$f" ] || echo "gone"
