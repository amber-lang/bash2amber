#!/bin/bash
a=(p q r)
unset 'a[2]'
a=("${a[@]}" t)
echo "${!a[*]}"
