#!/bin/bash
i=5
(( i = i * 2 ))
echo "$i"
(( i += 3 ))
echo "$i"
(( i -= 1 ))
(( i *= 2 ))
echo "$i"
(( i /= 3 ))
echo "$i"
(( i %= 4 ))
echo "$i"
