#!/bin/bash
wrap() { echo "[$1]"; }
inner() { echo "in-$1"; }
out=$(wrap "$(inner x)")
echo "$out"
echo "$(wrap "$(wrap "$(inner deep)")")"
