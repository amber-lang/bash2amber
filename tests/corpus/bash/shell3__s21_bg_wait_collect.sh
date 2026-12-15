#!/bin/bash
work() { sleep 0.1; echo "job $1 done"; }
work 1 > j1.txt &
p1=$!
work 2 > j2.txt &
wait "$p1"
echo "p1 rc=$?"
wait
cat j1.txt j2.txt
