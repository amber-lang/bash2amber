#!/bin/bash
line="42 apples"
count=${line%% *}
echo $(( count * 2 ))
ver="3.14"
major=${ver%%.*}
echo $(( major + 1 ))
str="  17"
echo $(( str + 1 ))
