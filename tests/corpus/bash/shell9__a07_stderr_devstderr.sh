#!/bin/bash
echo "to-stderr" > /dev/stderr
echo "to-stdout"
echo "via-fd2" >/dev/fd/2
printf 'fd3\n' 3>&1 >&2 1>&3 | cat
