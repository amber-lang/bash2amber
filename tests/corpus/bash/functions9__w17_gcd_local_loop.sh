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
echo "$(gcd 48 18) $(gcd 17 5) $(gcd 0 9)"
