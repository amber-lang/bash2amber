#!/bin/bash
declare -i total=0
total+=5
total+=$((3))
echo "total=$total"
total=total*2
echo "total=$total"
