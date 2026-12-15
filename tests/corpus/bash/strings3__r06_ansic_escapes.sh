#!/bin/bash
s=$'tab\there\nnewline \x41 \101 end'
echo "$s"
printf '%s\n' $'quote\'s'
echo ${#s}
