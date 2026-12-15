#!/bin/bash
msg="-n is literal here"
echo -- "$msg"
echo "no newline" && echo "next"
echo -e "a\tb" | od -An -c | tr -s ' '
