#!/bin/bash
printf '%s\n' apple pear apple fig pear apple > fruits.txt
sort fruits.txt | uniq -c | sort -rn | head -2
awk '{ total[$1]++ } END { for (k in total) print k, total[k] | "sort" }' fruits.txt
