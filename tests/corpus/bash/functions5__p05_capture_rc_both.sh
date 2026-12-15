#!/bin/bash
count_files() {
  local n=0 f
  for f in "$@"; do
    [ -e "$f" ] && n=$((n + 1))
  done
  echo "$n"
  [ "$n" -gt 0 ]
}
out=$(count_files /nonexistent_a /nonexistent_b); rc=$?
echo "out=[$out] rc=$rc"
out=$(count_files /bin/sh /nonexistent_b /); rc=$?
echo "out=[$out] rc=$rc"
if out=$(count_files /tmp /etc/hostname_nope); then echo "yes $out"; else echo "no $out"; fi
