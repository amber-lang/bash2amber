#!/bin/bash
read -r -n 3 first <<< "abcdef"
echo "first=$first"
read -r -n 2 second <<< "xy"
echo "second=$second"
