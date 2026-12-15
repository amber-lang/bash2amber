#!/bin/bash
printf -v msg 'value=%03d' 7
echo "$msg"
printf -v s '%s %s' foo bar
echo "[$s]"
printf '%q\n' "a b"
