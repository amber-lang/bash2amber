#!/bin/bash
w=(one two three four five)
echo "${w[@]:2}"
echo "${w[@]: -2}"
echo "${w[@]:1:3}"
echo "${w[*]:0:1}"
