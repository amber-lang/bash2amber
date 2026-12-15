#!/bin/bash
printf -v code '%03d-%s' 7 abc
echo "$code"
printf -v line '%*s' 5 x
echo "[$line]"
