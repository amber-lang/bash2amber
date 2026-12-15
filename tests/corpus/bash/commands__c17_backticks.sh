#!/bin/bash
today_user=`echo root-like`
echo "user=$today_user"
n=`printf '%s' abc | wc -c | tr -d ' '`
echo "n=$n"
