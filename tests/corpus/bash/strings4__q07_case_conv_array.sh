#!/bin/bash
arr=(alpha Beta gamma)
up=("${arr[@]^^}")
echo "${up[@]}"
echo "${arr[@]^}"
echo "${arr[@],,}"
echo "${arr[0]^^}"
