#!/bin/bash
(( a = b = 5 ))
echo "$a $b"
(( c = d += 2 ))
echo "$c $d"
if (( (e = a * 3) > 10 )); then echo "e=$e big"; fi
echo "e now $e"
