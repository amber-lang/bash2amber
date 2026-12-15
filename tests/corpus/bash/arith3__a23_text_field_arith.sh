#!/bin/bash
rec="alice:31:140"
age=${rec#*:}
age=${age%%:*}
echo $(( age + 1 ))
line="7 files changed"
n=${line%% *}
echo $(( n * 3 ))
