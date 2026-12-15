#!/bin/bash
build() {
    local acc="$1"
    shift
    for p in "$@"; do
        acc="$acc/$p"
    done
    result=$acc
}
build "" usr local bin
echo "$result"
build "$result" "x y"
echo "$result"
