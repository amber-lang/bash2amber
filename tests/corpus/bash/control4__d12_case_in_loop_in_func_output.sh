#!/bin/bash
classify() {
  local item
  for item in "$@"; do
    case "$item" in
      [0-9]*) printf 'num:%s\n' "$item" ;;
      *.txt|*.md) printf 'doc:%s\n' "$item"; continue ;;
      -*) printf 'opt:%s\n' "${item#-}" ;;
      *) printf 'other:%s\n' "$item"; break ;;
    esac
    printf 'seen\n'
  done
  printf 'end\n'
}
res=$(classify 1x a.txt -v zed 9 b)
echo "$res"
lines=$(classify -q)
echo "[$lines]"
