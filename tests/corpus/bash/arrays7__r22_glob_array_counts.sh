#!/bin/bash
touch b.txt a.txt c.log d.txt
txt=(*.txt)
log=(*.log)
echo "txt=${#txt[@]} log=${#log[@]}"
echo "${txt[*]}"
none=(*.zip)
echo "none=${#none[@]} first=${none[0]}"
