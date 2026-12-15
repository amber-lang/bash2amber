#!/bin/bash
files=(a.txt b.log c.txt)
echo "${files[@]/txt/md}"
echo "${files[@]//./_}"
echo "${files[@]/#/dir/}"
echo "${files[@]/%/.bak}"
