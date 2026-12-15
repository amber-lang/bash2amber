#!/bin/bash
set -C
save() { echo "$1" > "$2"; }
save alpha target.txt
save beta target.txt 2>/dev/null || echo "refused"
cat target.txt
save gamma target.txt >| /dev/null
echo "$(cat target.txt)"
