#!/bin/bash
printf 'alpha\nbeta\ngamma\n' > data.txt
IFS= read -r -d '' whole < data.txt
printf '[%s]\n' "$whole"
echo "len=${#whole}"
