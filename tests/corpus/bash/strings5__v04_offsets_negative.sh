#!/bin/bash
s="hello world"
echo "${s: -5}"
echo "${s:0:-6}"
echo "${s: -5:3}"
t=abc
echo "${t:1}${t:(-1)}"
