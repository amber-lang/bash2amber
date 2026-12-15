#!/bin/bash
# Edit a hosts-like file: add, remove, and replace entries idempotently
set -e
hosts=$(mktemp)
trap 'rm -f "$hosts"' EXIT
printf '%s\n' "127.0.0.1 localhost" "10.0.0.5 db.local" "10.0.0.6 cache.local" > "$hosts"

set_host() {
    local ip=$1 name=$2 tmp
    tmp=$(mktemp)
    awk -v name="$name" '$2 != name' "$hosts" > "$tmp"
    printf '%s %s\n' "$ip" "$name" >> "$tmp"
    mv "$tmp" "$hosts"
}

remove_host() {
    local name=$1
    local before after
    before=$(wc -l < "$hosts")
    sed -i.bak "/[[:space:]]$name\$/d" "$hosts"
    rm -f "$hosts.bak"
    after=$(wc -l < "$hosts")
    echo "removed $((before - after)) line(s) for $name"
}

set_host 10.0.0.7 db.local
set_host 10.0.0.9 api.local
set_host 10.0.0.9 api.local
remove_host cache.local
remove_host nothere.local

echo "--- contents"
cat "$hosts"
echo "--- lookup"
for h in db.local api.local cache.local; do
    if ip=$(awk -v n="$h" '$2 == n {print $1; exit}' "$hosts"); then
        echo "$h -> ${ip:-none}"
    else
        echo "$h -> missing"
    fi
done
echo "total: $(grep -c . "$hosts")"
