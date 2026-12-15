#!/bin/bash
pat='h*'
a=hello
if [[ $a == $pat ]]; then echo "matched"; else echo "no"; fi
