#!/bin/bash
gcd() {
    local a=$1 b=$2 t
    while (( b != 0 )); do
        t=$(( a % b ))
        a=$b
        b=$t
    done
    echo "$a"
}
lcm() {
    local g
    g=$(gcd "$1" "$2")
    echo $(( $1 / g * $2 ))
}
echo "gcd=$(gcd 84 36) lcm=$(lcm 4 6)"
echo "gcd neg: $(gcd -12 18)"
echo "lcm 7 13: $(lcm 7 13)"
