#!/bin/bash
d=$(mktemp -d)
printf 'hello\nworld\n' > "$d/g.txt"
content=$(< "$d/g.txt")
echo "[$content]"
echo "${content//$'\n'/,}"
