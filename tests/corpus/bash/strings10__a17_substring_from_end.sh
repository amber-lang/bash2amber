#!/bin/bash
f="report-final.pdf"
ext=${f##*.}
base=${f%.*}
echo "$base / $ext"
echo "${f:(-3)}"
echo "${f:0:6}"
echo "${f: -4:2}"
