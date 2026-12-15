#!/bin/bash
sorted_unique() {
    printf '%s\n' "$@" | sort -u
}
names=(pear apple pear banana apple)
sorted_unique "${names[@]}"
echo "count: $(sorted_unique "${names[@]}" | wc -l)"
