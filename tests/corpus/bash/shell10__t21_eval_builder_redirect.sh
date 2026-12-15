#!/bin/bash
d=$(mktemp -d)
cmd="echo built > '$d/b.txt'"
eval "$cmd"
cat "$d/b.txt"
run() { "$@" 2>&1; }
run ls /nonexistent_dir_xyz_123 | grep -c 'No such' || true
