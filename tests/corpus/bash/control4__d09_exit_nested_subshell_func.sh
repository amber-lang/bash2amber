#!/bin/bash
inner() { exit 12; }
middle() { ( inner ); echo "middle after subshell rc=$?"; return 3; }
outer() { middle; echo "outer rc=$?"; }
outer
echo "main rc=$?"
out=$(inner; echo "still here")
echo "out=[$out]"
exit 1
