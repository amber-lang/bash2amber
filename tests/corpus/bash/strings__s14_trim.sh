#!/bin/bash
f="/home/user/archive.tar.gz"
echo "${f%.*}"
echo "${f%%.*}"
echo "${f##*/}"
echo "${f#*/}"
echo "${f%/*}"
