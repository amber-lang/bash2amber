#!/bin/bash
d=$(mktemp -d)
mkdir "$d/sub"
touch "$d/sub/f"
ls "$d/sub"
rm -rf "$d"
echo done
