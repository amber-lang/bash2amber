#!/bin/bash
msg="hello   big world"
echo $msg
echo "$msg"
printf '%s\n' $msg
printf '%s\n' "$msg" | wc -w
