#!/bin/bash
find_first_even() {
    local x
    for x in "$@"; do
        if (( x % 2 == 0 )); then
            echo "$x"
            return 0
        fi
    done
    return 1
}
find_first_even 1 3 6 8
echo "rc=$?"
find_first_even 1 3 5 || echo "none found"
