#!/bin/bash
s=a:b:c; IFS=: ; set -- $s; unset IFS; echo "$# $2"
x=hello; echo ${x^^} ${x^} ${x:1:3}
a=(x y z); echo ${a[@]/y/Y}; echo "${#a[*]}"
