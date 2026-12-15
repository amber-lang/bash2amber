#!/bin/bash
exec 3>data.txt
echo "one" >&3
echo "two" >&3
exec 3>&-
cat data.txt
