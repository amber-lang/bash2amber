#!/bin/bash
a='*'
b='a b'
c='$x'
if [[ $a == '*' ]]; then echo "star eq"; fi
if [[ "$b" == "a b" ]]; then echo "space eq"; fi
if [ "$c" = '$x' ]; then echo "dollar eq"; fi
if [ "$a" = "*" ]; then echo "star2"; fi
if [[ 'x\y' == 'x\y' ]]; then echo "bs eq"; fi
if [[ "a]b" == a\]b ]]; then echo "bracket eq"; fi
if [[ "-n" == "-n" ]]; then echo "dash eq"; fi
[ "~" = "~" ] && echo "tilde eq"
[[ "a|b" != "a" ]] && echo "pipe neq"
