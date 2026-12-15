#!/bin/bash
fill() {
    printf -v "$1" '%s-%s' "$2" "${3:-none}"
}
fill out1 x
fill out2 y "two parts"
echo "$out1 / $out2"
