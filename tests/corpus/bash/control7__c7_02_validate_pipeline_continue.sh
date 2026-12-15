#!/bin/bash
fails=0
ok=0
for rec in "alice:30" "bob:" ":5" "carol:x" "dan:41" "eve:-1"; do
  name=${rec%%:*}
  age=${rec#*:}
  if [ -z "$name" ]; then
    echo "skip: no name"
    fails=$((fails + 1))
    continue
  fi
  if [ -z "$age" ]; then
    echo "skip $name: no age"; fails=$((fails+1)); continue
  fi
  case $age in
    *[!0-9]*) echo "bad age for $name: $age"; fails=$((fails+1)); continue ;;
  esac
  if [ "$age" -gt 40 ]; then
    echo "$name senior"
  else
    echo "$name ok"
  fi
  ok=$((ok+1))
done
echo "ok=$ok fails=$fails"
exit "$fails"
