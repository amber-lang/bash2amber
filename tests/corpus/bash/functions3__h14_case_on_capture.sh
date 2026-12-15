#!/bin/bash
kind() {
  case "$1" in
    *.txt) echo text ;;
    *.sh) echo script ;;
    *) echo other ;;
  esac
}
for f in notes.txt run.sh img.png; do
  case "$(kind "$f")" in
    text) echo "$f is text" ;;
    script) echo "$f is script" ;;
    *) echo "$f unknown" ;;
  esac
done
