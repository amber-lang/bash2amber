#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkfifo pipe1
(printf 'through fifo\n' > pipe1) &
read -r msg < pipe1
wait
echo "msg=$msg"
cd /; rm -rf "$d"
