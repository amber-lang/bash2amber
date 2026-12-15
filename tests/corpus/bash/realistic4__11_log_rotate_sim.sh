#!/bin/bash
# Simulate log rotation in a temp directory
work=$(mktemp -d)
cd "$work" || exit 1
keep=3
for i in 1 2 3 4 5; do
    printf 'entry %d\n' "$i" > app.log
    echo "generation $i" >> app.log
    # rotate: shift older generations up
    for ((n = keep; n >= 1; n--)); do
        prev=$((n - 1))
        if [ "$n" -eq 1 ]; then
            src=app.log
        else
            src=app.log.$prev
        fi
        if [ -f "$src" ]; then
            if [ "$n" -gt "$keep" ]; then
                rm -f "app.log.$n"
            fi
            mv "$src" "app.log.$n"
        fi
    done
    : > app.log
done
ls
for f in app.log.*; do
    printf '%s: %s\n' "$f" "$(head -n1 "$f")"
done
cnt=$(ls app.log.* 2>/dev/null | wc -l)
echo "rotated files kept: $cnt"
cd /
rm -rf "$work"
