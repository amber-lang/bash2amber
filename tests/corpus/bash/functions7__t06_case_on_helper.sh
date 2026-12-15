#!/bin/bash
kind_of() {
  case "$1" in
    *.sh) echo script ;;
    *.txt|*.md) echo text ;;
    *) echo unknown ;;
  esac
}
for f in run.sh notes.md photo.png; do
  case $(kind_of "$f") in
    script) echo "$f: run it" ;;
    text) echo "$f: read it" ;;
    *) echo "$f: skip" ;;
  esac
done
