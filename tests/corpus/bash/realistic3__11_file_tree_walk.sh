#!/bin/bash
# build a tree in a temp dir and walk it recursively
root=$(mktemp -d) || exit 1
cleanup() { rm -rf "$root"; }
trap cleanup EXIT
mkdir -p "$root/src/lib" "$root/src/bin" "$root/docs"
touch "$root/src/lib/a.c" "$root/src/lib/b.h" "$root/src/bin/main.c" "$root/README"
echo "hello" > "$root/docs/notes.txt"
walk() {
    local dir=$1 depth=${2:-0} entry indent=""
    for ((d = 0; d < depth; d++)); do indent+="  "; done
    for entry in "$dir"/*; do
        [ -e "$entry" ] || continue
        local base=${entry##*/}
        if [ -d "$entry" ]; then
            echo "${indent}${base}/"
            walk "$entry" $((depth + 1))
        else
            echo "${indent}${base} ($(wc -c < "$entry" | tr -d ' ') bytes)"
        fi
    done
}
walk "$root"
count=$(find "$root" -type f | wc -l)
echo "files: ${count// /}"
