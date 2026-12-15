#!/bin/bash
a=$(mktemp); b=$(mktemp)
printf '%s\n' apple banana cherry date > "$a"
printf '%s\n' banana date fig > "$b"
echo "only-first:"; comm -23 "$a" "$b"
echo "common:"; comm -12 "$a" "$b" | paste -sd' ' -
echo "only-second: $(comm -13 "$a" "$b" | wc -l | tr -d ' ')"
rm -f "$a" "$b"
