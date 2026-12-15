#!/bin/bash
a="apple"
b="banana"
if [[ "$a" < "$b" ]]; then echo "a<b"; fi
if [[ "$b" > "$a" ]]; then echo "b>a"; fi
if [ "$a" = "apple" ] && [ "$b" != "apple" ]; then echo "eq ok"; fi
if [[ -z "" && -n "x" ]]; then echo "empty tests ok"; fi
if [[ "abc" == a* ]]; then echo "glob match"; fi
if [[ "abc" =~ ^a(b)c$ ]]; then echo "re ${BASH_REMATCH[1]}"; fi
