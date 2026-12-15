#!/bin/bash
files=(/a/x.txt /b/y.txt /c/d/z.log)
echo "${files[@]#/*/}"
echo "${files[@]##*/}"
