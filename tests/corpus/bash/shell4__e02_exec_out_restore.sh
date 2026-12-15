#!/bin/bash
exec 5>&1
exec >out.txt
echo "captured line"
exec 1>&5 5>&-
echo "back on stdout"
cat out.txt
