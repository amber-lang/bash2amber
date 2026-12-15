#!/bin/bash
a=(p q r)
unset 'a[1]'
a+=(t)
echo "${!a[*]}"
