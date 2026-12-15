#!/bin/bash
printf 'one two\nthree\n' > words.txt
wc -w < words.txt
count=$(wc -l <words.txt)
echo "lines=$count"
read -r first < words.txt
echo "first=[$first]"
