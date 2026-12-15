#!/bin/bash
modpow() {
    local base=$1 exp=$2 mod=$3 result=1
    base=$(( base % mod ))
    while (( exp > 0 )); do
        if (( exp & 1 )); then
            result=$(( result * base % mod ))
        fi
        base=$(( base * base % mod ))
        exp=$(( exp >> 1 ))
    done
    echo "$result"
}
echo "2^10 mod 1000 = $(modpow 2 10 1000)"
echo "3^200 mod 1009 = $(modpow 3 200 1009)"
echo "7^0 mod 13 = $(modpow 7 0 13)"
echo "12345^67 mod 99991 = $(modpow 12345 67 99991)"
