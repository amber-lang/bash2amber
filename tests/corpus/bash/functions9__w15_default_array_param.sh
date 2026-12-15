#!/bin/bash
f() {
    local -a items=("${@:-none}")
    printf '%s\n' "${items[@]}"
    echo "n=${#items[@]}"
}
f
f a "b c"
