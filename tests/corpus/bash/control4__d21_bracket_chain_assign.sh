#!/bin/bash
n=5
[ $n -gt 3 ] && res=big || res=small
echo "res=$res"
[ $n -gt 9 ] && res2=big || res2=small
echo "res2=$res2"
[ -d /nonexistent_qq ] || [ $n -eq 5 ] && flag=1
echo "flag=${flag:-0}"
