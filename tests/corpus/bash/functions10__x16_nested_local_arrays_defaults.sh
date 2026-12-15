#!/bin/bash
outer() {
    local -a items=("$@")
    inner "${items[@]}"
    echo "outer has ${#items[@]} items"
}
inner() {
    local -a items=()
    local x
    for x in "$@"; do items+=("<$x>"); done
    echo "inner: ${items[*]}"
}
outer a b c
