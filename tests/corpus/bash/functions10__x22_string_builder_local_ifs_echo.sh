#!/bin/bash
csv_row() {
    local out="" field
    for field in "$@"; do
        out+="${out:+,}$field"
    done
    printf '%s\n' "$out"
}
csv_row name "age" "city, state" 42
csv_row
