#!/bin/bash
set -u
greeting="hi"
echo "$greeting"
echo "${missing:-default}"
echo "$undefined_var"
echo "not reached"
