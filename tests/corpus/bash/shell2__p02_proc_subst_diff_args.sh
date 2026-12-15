#!/bin/bash
printf 'a\nb\nc\n' > left.txt
printf 'a\nx\nc\n' > right.txt
cat <(sort left.txt) <(sort -r right.txt)
