#!/bin/bash
flags() {
    local verbose=$1
    echo "cmd${verbose:+ -v}${2:+ --name=$2} end"
}
flags ""
flags 1
flags "" bob
flags 1 bob
