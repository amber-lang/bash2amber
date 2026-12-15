#!/bin/bash
name=world
count=3
cat > tpl.txt <<TPL
hello ${name}
count is $((count + 1))
path is $(echo ok)
TPL
sed 's/hello/bye/' tpl.txt > final.txt
cat final.txt
while IFS= read -r l; do echo "> $l"; done < final.txt
