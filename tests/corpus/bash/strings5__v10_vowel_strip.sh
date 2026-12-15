#!/bin/bash
s="Programming Language"
echo "${s//[aeiouAEIOU]/}"
echo "${s//[[:space:]]/_}"
echo "${s//[^a-z]/}"
echo "${s//g/G}" "${s//[gr]/}"
