#!/bin/bash
seq 1 12 > nums.txt
sed -n '3,5p' nums.txt | paste -sd+ - | bc 2>/dev/null || sed -n '3,5p' nums.txt | tr '\n' ' '; echo
sed -n '$p' nums.txt
sed -n '2~4p' nums.txt | tr '\n' ,; echo
sed -n -e '/^1$/{p;q}' nums.txt
rm -f nums.txt
