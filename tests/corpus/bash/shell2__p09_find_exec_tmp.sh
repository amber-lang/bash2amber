#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
mkdir sub
echo hi > sub/a.log
echo yo > b.log
find . -name '*.log' -type f -exec wc -c {} \; | sort
rm -rf "$d"
