#!/bin/bash
true
echo "a=$?"
false
echo "b=$?"
grep -q zzz /dev/null
echo "c=$?"
(exit 7)
echo "d=$?"
