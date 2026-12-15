#!/bin/bash
printf 'seed\n' > rw.txt
exec 3<> rw.txt
read -r -u 3 line
echo "read: $line"
printf 'appended\n' >&3
exec 3>&-
cat rw.txt
