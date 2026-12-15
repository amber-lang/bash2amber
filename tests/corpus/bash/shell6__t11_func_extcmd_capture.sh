#!/bin/bash
size_of() {
  wc -c < "$1" | tr -d ' '
}
count_matches() {
  local f=$1 p=$2
  grep -c -- "$p" "$f"
}
d=$(mktemp -d); cd "$d" || exit 1
printf 'hello\nworld\nhello again\n' > words.txt
s=$(size_of words.txt)
m=$(count_matches words.txt hello)
echo "size=$s matches=$m"
if m2=$(count_matches words.txt nope); then echo "found"; else echo "none rc=$?"; fi
cd /; rm -rf "$d"
