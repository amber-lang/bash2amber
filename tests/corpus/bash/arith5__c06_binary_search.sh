#!/bin/bash
bsearch() {
    local -a arr=(2 3 5 7 11 13 17 19 23)
    local target=$1 lo=0 hi=$(( ${#arr[@]} - 1 )) mid
    while (( lo <= hi )); do
        mid=$(( (lo + hi) / 2 ))
        if (( arr[mid] == target )); then
            echo "found at $mid"
            return 0
        elif (( arr[mid] < target )); then
            lo=$(( mid + 1 ))
        else
            hi=$(( mid - 1 ))
        fi
    done
    echo "not found (lo=$lo)"
    return 1
}
bsearch 13; echo "rc=$?"
bsearch 4; echo "rc=$?"
bsearch 23; echo "rc=$?"
