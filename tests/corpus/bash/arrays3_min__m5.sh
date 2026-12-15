#!/bin/bash
a=(p q r)
unset 'a[1]'
a[5]=t
echo "${!a[*]}"
