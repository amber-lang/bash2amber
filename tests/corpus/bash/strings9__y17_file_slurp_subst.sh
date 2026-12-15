#!/bin/bash
printf 'alpha\nbeta\n\n\n' > data.txt
c=$(<data.txt)
echo "[$c]"
echo "words=$(wc -w < data.txt)"
