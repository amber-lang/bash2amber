#!/bin/bash
d=$(mktemp -d)
printf 'a b\nc\n' > "$d/one"
printf 'x\n' > "$d/two"
read -r lines words chars < <(cat "$d/one" "$d/two" | wc -lwc)
echo "lines=$lines words=$words chars=$chars"
