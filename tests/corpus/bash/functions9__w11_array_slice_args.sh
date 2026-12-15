#!/bin/bash
sum() {
    local t=0 n
    for n in "$@"; do (( t += n )); done
    echo "$t"
}
arr=(1 2 3 4 5)
sum "${arr[@]:1:3}"
sum "${arr[@]: -2}"
