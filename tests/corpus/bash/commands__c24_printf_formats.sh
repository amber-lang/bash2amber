#!/bin/bash
printf '%s|%5s|%-5s|\n' abc ab ab
printf '%d items at %.2f each\n' 3 1.5
printf '%x %o %c\n' 255 8 65
printf '%s\n' one two
printf -v msg 'val=%03d' 7
echo "$msg"
