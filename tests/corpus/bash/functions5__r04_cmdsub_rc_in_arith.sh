#!/bin/bash
check() { [ "$1" -gt 3 ]; }
echo $(( $(check 2; echo $?) + 10 ))
x=$(check 9; echo $?); echo "x=$x"
