#!/bin/bash
printf 'first line\nsecond\n' > note.txt
content=$(< note.txt)
echo "[$content]"
echo "len=${#content}"
lines=$(< note.txt wc -l)
echo "wc=$lines"
