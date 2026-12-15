#!/bin/bash
copy_file() {
    (( $# < 2 )) && { echo "usage: copy_file SRC DST" >&2; return 1; }
    local src=$1 dst=$2
    echo "copying $src to $dst"
}
copy_file a.txt
echo "rc=$?"
copy_file a.txt b.txt
echo "rc=$?"
