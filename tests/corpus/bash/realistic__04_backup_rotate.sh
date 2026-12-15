#!/bin/bash
WORK=$(mktemp -d)
cd "$WORK" || exit 1
mkdir backups
for i in 1 2 3 4 5; do
    echo "data $i" > "data.txt"
    cp data.txt "backups/backup_$i.txt"
done
keep=3
count=$(ls backups | wc -l)
echo "before: $count"
while [ "$(ls backups | wc -l)" -gt "$keep" ]; do
    oldest=$(ls backups | sort | head -n 1)
    rm -f "backups/$oldest"
    echo "removed $oldest"
done
for f in backups/*; do
    echo "kept $(basename "$f"): $(cat "$f")"
done
cd / && rm -rf "$WORK"
