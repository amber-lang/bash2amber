#!/bin/bash
join() {
    local IFS=,
    echo "$*"
}
items=("a b" "c" "")
r=$(join "${items[@]}")
echo "<$r>"
echo "len=${#r}"
