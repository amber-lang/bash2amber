#!/bin/bash
s="hello aeiou world"
echo "${s,,[AEIOU]}"
echo "${s^^[hw]}"
