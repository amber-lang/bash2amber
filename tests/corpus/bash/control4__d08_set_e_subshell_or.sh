#!/bin/bash
set -e
r=$( { echo a; false; echo b; } ; echo c )
echo "r=[$r]"
( set -e; false; echo "inner-unreached" ) || echo "sub-or"
(
  false
  echo "not reached in subshell"
) || echo "group-or $?"
echo "end"
