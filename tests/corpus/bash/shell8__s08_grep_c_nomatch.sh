#!/bin/bash
printf 'one\ntwo\nthree\n' > nums.txt
n=$(grep -c 'o' nums.txt)
echo "o-lines=$n"
m=$(grep -c 'zzz' nums.txt 2>/dev/null)
rc=$?
echo "zzz=$m rc=$rc"
grep -c -v 'o' nums.txt
rm -f nums.txt
