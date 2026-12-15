#!/bin/bash
line="size=1024 width=80x24 depth=-3"
size=${line#size=}; size=${size%% *}
w=${line#*width=}; w=${w%% *}
cols=${w%x*}; rows=${w#*x}
depth=${line##*depth=}
echo "size*2=$(( size * 2 ))"
echo "area=$(( cols * rows ))"
echo "depth abs=$(( depth < 0 ? -depth : depth ))"
digits=${line//[^0-9]/}
echo "all digits: $digits"
echo "digit sum of 1024: $(( ${size:0:1} + ${size:1:1} + ${size:2:1} + ${size:3:1} ))"
