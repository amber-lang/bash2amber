#!/bin/bash
d=$(mktemp -d); mkdir "$d/inner dir"
start=$PWD
cd "$d" || exit 1
inner=$(cd "inner dir" && pwd | sed "s|$d|D|")
echo "inner=$inner"
echo "after=$(pwd | sed "s|$d|D|")"
cd "$start"; rm -rf "$d"
