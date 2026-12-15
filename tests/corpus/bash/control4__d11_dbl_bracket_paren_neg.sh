#!/bin/bash
a=3; b=""; s="foo.txt"
if [[ ( $a -gt 2 && -z $b ) || ! ( $s == *.md ) ]]; then echo one; fi
if [[ ! -n $b && ( $s == *.txt || $a -eq 9 ) ]]; then echo two; fi
if ! [[ -z $b ]] && [[ $a -lt 10 ]]; then echo three; fi
[[ $s == f* && ( $a -eq 1 || $a -eq 3 ) ]]; echo "four=$?"
[[ -n $b || ! ( -e $s ) ]]; echo "five=$?"
