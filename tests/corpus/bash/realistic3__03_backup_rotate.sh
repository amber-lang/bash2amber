#!/bin/bash
# backup rotation inside a temp dir
set -u
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
mkdir data
for i in 1 2 3 4 5; do
    printf 'payload %d\n' "$i" > "data/file$i.txt"
done
keep=3
backup_dir=backups
mkdir -p "$backup_dir"
make_backup() {
    local n=$1 name
    name="$backup_dir/snap_$(printf '%03d' "$n").tar"
    tar -cf "$name" -C data . 2>/dev/null || { echo "tar failed"; return 1; }
    echo "created $name"
}
rotate() {
    local -a snaps
    snaps=( $(ls "$backup_dir" | sort) )
    local total=${#snaps[@]}
    local excess=$(( total - keep ))
    if (( excess > 0 )); then
        for s in "${snaps[@]:0:excess}"; do
            rm -f -- "$backup_dir/$s"
            echo "removed $s"
        done
    fi
    echo "remaining: ${#snaps[@]} -> $(( total > keep ? keep : total ))"
}
for n in 1 2 3 4 5; do
    make_backup "$n" || break
    rotate > /dev/null
done
rotate
ls "$backup_dir" | sed 's/^/  /'
echo "data files: $(ls data | wc -l | tr -d ' ')"
