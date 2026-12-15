#!/bin/bash
d=$(mktemp -d); mkdir "$d/x y" "$d/z"
src="$d/x y"
cd "$src" && cd "$d/z"
cd - >/dev/null && pwd | sed "s|$d|D|"
cd "$d" && cd "x y" && echo "in: $(basename "$PWD")"
cd /; rm -rf "$d"
