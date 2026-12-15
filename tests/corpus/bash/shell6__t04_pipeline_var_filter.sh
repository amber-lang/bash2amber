#!/bin/bash
filter='grep -v skip | sort -r'
printf 'beta\nskip me\nalpha\ngamma\n' | $filter
count_cmd="wc -l"
n=$(printf 'a\nb\n' | $count_cmd)
echo "n=${n// /}"
