#!/bin/bash
util::join() {
    local IFS=$1; shift
    echo "$*"
}
util::join - a b c
