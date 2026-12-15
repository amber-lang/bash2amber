#!/bin/bash
text="the quick brown fox
jumps over the lazy dog"
words=$(echo "$text" | wc -w)
lines=$(printf '%s\n' "$text" | wc -l)
echo "words: $words"
echo "lines: $lines"
