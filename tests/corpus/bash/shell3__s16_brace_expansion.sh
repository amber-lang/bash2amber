#!/bin/bash
echo {a,b,c}{1,2}
echo {1..5}
echo {05..10..2}
echo pre{x,y}post
for f in file{1..3}.txt; do echo "$f"; done
mkdir -p dir/{alpha,beta}/sub
ls dir
