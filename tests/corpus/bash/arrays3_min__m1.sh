#!/bin/bash
a=(p q r s)
unset 'a[1]'
a+=(t)
echo "${!a[*]}"
