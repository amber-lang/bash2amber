#!/bin/bash
echo -e 'one\ttwo\nthree\c'
echo " <-- no newline above"
echo -ne 'a\x41\n'
echo -n "n-flag " && echo "x"
echo -- -dash-arg
printf -- '-n\n'
