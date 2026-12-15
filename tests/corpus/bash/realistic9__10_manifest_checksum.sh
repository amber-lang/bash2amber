#!/usr/bin/env bash
# Build a manifest of files in a tree with cksum, NUL-safe, sorted.

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/src/lib" "$work/src/with space" "$work/docs"
printf 'alpha\n' > "$work/src/a.txt"
printf 'beta beta\n' > "$work/src/lib/b.txt"
printf 'gamma\n' > "$work/src/with space/c file.txt"
printf '# readme\n' > "$work/docs/README.md"
: > "$work/src/empty.txt"

manifest() {
    local root=$1
    (
        cd "$root" || exit 1
        find . -type f -print0 | sort -z | while IFS= read -r -d '' f; do
            sum=$(cksum < "$f")
            set -- $sum
            printf '%10d %8d %s\n' "$1" "$2" "${f#./}"
        done
    )
}

manifest "$work" | tee "$work/manifest.txt"
count=$(wc -l < "$work/manifest.txt")
echo "files: $(( count ))"
bytes=0
while read -r crc size name; do
    bytes=$(( bytes + size ))
done < "$work/manifest.txt"
echo "total bytes: $bytes"
