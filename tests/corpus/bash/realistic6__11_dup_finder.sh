#!/bin/bash
# Find duplicate files by content checksum in a temp directory
root=$(mktemp -d)
mkdir -p "$root/a/sub" "$root/b"
printf 'alpha\n' > "$root/a/one.txt"
printf 'beta\n'  > "$root/a/two.txt"
printf 'alpha\n' > "$root/a/sub/copy_of_one.txt"
printf 'gamma\n' > "$root/b/three.txt"
printf 'beta\n'  > "$root/b/two_again.txt"
printf 'delta\n' > "$root/b/unique.txt"

declare -A seen
dups=0
cd "$root" || exit 1
while read -r sum size path; do
  if [ -n "${seen[$sum]:-}" ]; then
    echo "dup: $path (same as ${seen[$sum]}, $size bytes)"
    dups=$((dups + 1))
  else
    seen[$sum]=$path
  fi
done < <(find . -type f -print0 | sort -z | xargs -0 cksum | awk '{print $1, $2, $3}')

echo "duplicates found: $dups"
echo "unique files: ${#seen[@]}"
cd / && rm -rf "$root"
