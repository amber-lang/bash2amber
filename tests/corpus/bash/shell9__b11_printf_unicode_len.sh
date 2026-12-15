#!/bin/bash
s=abc
echo "${#s} ${s:1:1} ${s: -1}"
printf '%5s|%-5s|\n' ab cd
printf '%05.1f %+d %e\n' 3.14159 7 12345
