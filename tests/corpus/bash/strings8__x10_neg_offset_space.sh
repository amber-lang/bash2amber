#!/bin/bash
s="filename.tar.gz"
echo "${s: -3}"
echo "${s: -7:4}"
echo "${s:0:-3}"
n=5
echo "${s:n:-n}"
