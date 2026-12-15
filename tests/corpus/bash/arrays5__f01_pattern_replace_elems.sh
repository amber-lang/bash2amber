#!/bin/bash
files=(main.c util.c test.c)
objs=("${files[@]/%.c/.o}")
echo "${objs[*]}"
echo "${#objs[@]}"
