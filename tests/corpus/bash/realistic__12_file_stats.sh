#!/bin/bash
DIR=$(mktemp -d)
cd "$DIR" || exit 1
printf 'alpha\nbeta\n' > a.txt
printf 'gamma\n' > b.log
printf 'delta\nepsilon\nzeta\n' > c.txt
total_lines=0
for f in *.txt; do
    n=$(wc -l < "$f")
    total_lines=$((total_lines + n))
    printf '%-8s %3d\n' "$f" "$n"
done
echo "total: $total_lines"
if [[ -f b.log && ! -d b.log ]]; then echo "b.log is a file"; fi
ls -1 | sed 's/\.[^.]*$//' | sort | paste -sd' ' -
cd / && rm -rf "$DIR"
