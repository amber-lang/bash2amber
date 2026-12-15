#!/bin/bash
d=$(mktemp -d)
printf 'ERROR\nWARN\n' > "$d/pats"
printf 'info ok\nERROR disk\nWARN cpu\ndebug\n' | grep -f "$d/pats" -n
printf 'x\n' | grep -F -e '' -c
