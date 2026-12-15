#!/bin/bash
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "cleanup $?"' EXIT
echo data > "$tmp"
exec 4< "$tmp"
read -r -u 4 got
echo "got=$got"
exec 4<&-
exit 4
