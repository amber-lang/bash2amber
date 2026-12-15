#!/bin/bash
first_line() { head -n1; }
printf 'one\ntwo\nthree\n' | { first_line; echo "rest:"; cat; }
