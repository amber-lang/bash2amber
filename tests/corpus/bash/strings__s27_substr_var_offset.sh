#!/bin/bash
s="0123456789"
n=3
echo "${s:n}"
echo "${s:n:n}"
echo "${s:$n-1:2}"
