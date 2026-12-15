#!/bin/bash
# Compare two directory trees created in a temp dir
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
left="$tmp/left"; right="$tmp/right"
mkdir -p "$left/sub" "$right/sub" "$right/only_right"
echo "alpha" > "$left/a.txt"
echo "alpha" > "$right/a.txt"
echo "beta" > "$left/b.txt"
echo "BETA" > "$right/b.txt"
echo "gamma" > "$left/sub/c.txt"
echo "only" > "$left/d.txt"
echo "x" > "$right/sub/e.txt"

list_tree() {
    (cd "$1" && find . -type f | sed 's|^\./||' | sort)
}

list_tree "$left" > "$tmp/l.lst"
list_tree "$right" > "$tmp/r.lst"
echo "left files: $(wc -l < "$tmp/l.lst" | tr -d ' ')"
echo "right files: $(wc -l < "$tmp/r.lst" | tr -d ' ')"

status=0
while read -r f; do
    if [ ! -e "$right/$f" ]; then
        echo "only in left: $f"; status=1
    elif ! cmp -s "$left/$f" "$right/$f"; then
        echo "differs: $f"; status=1
    fi
done < "$tmp/l.lst"

comm -13 "$tmp/l.lst" "$tmp/r.lst" | while read -r f; do
    echo "only in right: $f"
done

if [[ -d $right/only_right ]]; then
    echo "empty dir on right: $(find "$right/only_right" -mindepth 1 | wc -l) entries"
fi
exit $status
