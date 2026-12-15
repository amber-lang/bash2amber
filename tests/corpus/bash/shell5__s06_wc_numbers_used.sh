#!/bin/bash
printf 'one two three\nfour five\nsix\n' > words.txt
lines=$(wc -l < words.txt)
words=$(wc -w < words.txt)
echo "lines=$lines words=$words"
avg=$(( words / lines ))
echo "avg=$avg"
if [ "$lines" -gt 2 ]; then echo "big"; fi
