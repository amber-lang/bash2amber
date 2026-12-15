#!/bin/bash
root=$(mktemp -d)
mkdir -p "$root/src/lib" "$root/docs"
head -c 10 /dev/zero | tr '\0' a > "$root/src/main.c"
head -c 25 /dev/zero | tr '\0' b > "$root/src/lib/util.c"
head -c 3 /dev/zero | tr '\0' c > "$root/docs/readme.txt"
cd "$root" || exit 1
find . -type f | sort | while read -r f; do
  printf '%-22s %4s\n' "$f" "$(wc -c < "$f" | tr -d ' ')"
done
total=$(find . -type f -exec cat {} + | wc -c)
echo "total=$total"
rm -rf "$root"
