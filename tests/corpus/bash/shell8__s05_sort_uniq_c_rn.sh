#!/bin/bash
words="apple pear apple fig pear apple"
printf '%s\n' $words | sort | uniq -c | sort -rn
printf '%s\n' $words | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2 "=" $1}'
printf '%s\n' $words | sort -u | wc -l
