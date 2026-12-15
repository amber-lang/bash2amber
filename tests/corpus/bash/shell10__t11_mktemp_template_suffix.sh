#!/bin/bash
f=$(mktemp "${TMPDIR:-/tmp}/demo.XXXXXX.txt")
case "$f" in
  *.txt) echo "suffix ok" ;;
  *) echo "bad" ;;
esac
rm -f "$f"
[ -e "$f" ] && echo "still" || echo "gone"
