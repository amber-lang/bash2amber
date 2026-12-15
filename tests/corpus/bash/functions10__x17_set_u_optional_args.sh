#!/bin/bash
set -u
greet() {
    local name=${1-world}
    local suffix=${2-}
    echo "hello $name$suffix"
}
greet
greet bob
greet bob "!"
