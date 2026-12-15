#!/bin/bash
declare -i total=0
for n in 4 6 9; do
  total=total+n
done
echo "total=$total"
declare -i prod=1
for x in 2 3; do prod=prod*x; done
echo "prod=$prod"
