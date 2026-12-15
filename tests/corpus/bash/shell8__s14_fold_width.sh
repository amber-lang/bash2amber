#!/bin/bash
text="the quick brown fox jumps over the lazy dog"
printf '%s\n' "$text" | fold -w 12
printf '%s\n' "$text" | fold -s -w 15
printf '%s\n' "$text" | fold -w 10 | wc -l
