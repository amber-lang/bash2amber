#!/bin/bash
count_files() {
    shopt -s nullglob
    local files=("$1"/*)
    shopt -u nullglob
    echo "${#files[@]}"
}
mkdir -p d1 && touch d1/a d1/b
echo "d1: $(count_files d1)"
mkdir -p d2
echo "d2: $(count_files d2)"
