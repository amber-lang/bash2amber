#!/bin/bash
f() { return $(( $1 + 4 )); }
f 1
echo "code=$?"
echo "next=$(( $? * 10 ))"
f 10; x=$?
echo "x=$x"
