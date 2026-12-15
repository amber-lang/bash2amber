#!/bin/bash
a='x"y'
b="'z"
c=$a$b'"\'
echo "$c" "${#c}"
printf '%s\n' "$c" | od -c | head -1
