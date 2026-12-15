#!/bin/bash
work=$(mktemp -d)
cleanup() {
  rm -rf "$work"
  echo "cleaned"
}
trap cleanup EXIT
echo "a" > "$work/one"
echo "b" > "$work/two"
ls "$work" | wc -l
