#!/bin/bash
show() { printf '%s\n' "$1" "$2"; }
a='$HOME {x} \back "q" *star*'
show "$a" 'tab	here'
b="new
line"
show "$b" "end"
