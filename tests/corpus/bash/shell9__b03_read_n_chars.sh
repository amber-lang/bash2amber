#!/bin/bash
read -r -n 3 first <<< "abcdef"
echo "first=$first"
IFS= read -r -n 2 two <<< "xy"
echo "two=$two"
