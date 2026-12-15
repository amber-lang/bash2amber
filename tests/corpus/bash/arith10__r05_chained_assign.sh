#!/bin/bash
(( a = b = 3 ))
echo "a=$a b=$b"
(( c = (d = 4) + 1 ))
echo "c=$c d=$d"
e=f=1 2>/dev/null; echo "e=$e"
