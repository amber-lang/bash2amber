#!/bin/bash
line="42 apples"
count=${line%% *}
echo $(( count * 2 ))
