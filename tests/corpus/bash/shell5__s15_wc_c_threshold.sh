#!/bin/bash
printf 'abcdefghij' > blob.bin
size=$(wc -c < blob.bin)
size=${size// /}
echo "size=$size"
if (( size > 5 )); then echo "large"; fi
printf '%s\n' $((size * 1024))
