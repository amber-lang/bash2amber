#!/bin/bash
classify() {
  case "$1" in
    *.txt|*.md) return 0 ;;
    *.sh) return 1 ;;
    *) return 2 ;;
  esac
}
for f in notes.txt run.sh image.png readme.md; do
  classify "$f"
  rc=$?
  case $rc in
    0) echo "$f: text" ;;
    1) echo "$f: script" ;;
    *) echo "$f: other ($rc)" ;;
  esac
done
