#!/bin/bash
msg="abc
defg"
echo "len=${#msg}"
echo "${msg:2:4}" | od -c | head -n 2
echo "tail=${msg: -3}"
