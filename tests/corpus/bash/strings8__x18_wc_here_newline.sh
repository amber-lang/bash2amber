#!/bin/bash
s="abc"
wc -c <<< "$s"
printf %s "$s" | wc -c
n=$(wc -l <<< "$(printf 'x\ny\n')")
echo "lines=${n// /}"
