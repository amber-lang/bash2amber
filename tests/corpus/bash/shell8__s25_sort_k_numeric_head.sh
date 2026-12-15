#!/bin/bash
printf '%s\n' 'bob 30 nyc' 'amy 25 sf' 'cat 30 la' 'dan 9 ny' > people.txt
sort -k2,2nr -k1,1 people.txt | head -n 3 | awk '{ printf "%s(%s) ", $1, $2 } END { print "" }'
sort -t' ' -k3 people.txt | cut -d' ' -f1 | paste -sd' ' -
rm -f people.txt
