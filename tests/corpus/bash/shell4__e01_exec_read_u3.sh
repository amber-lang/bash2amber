#!/bin/bash
printf 'alpha\nbeta\ngamma\n' > in.txt
exec 3< in.txt
read -u 3 first
read -u 3 second
echo "first=$first second=$second"
exec 3<&-
