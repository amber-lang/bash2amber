#!/bin/bash
worker() { echo "worker $1 done"; }
( worker 1 > o1.txt ) &
( worker 2 > o2.txt ) &
wait
cat o1.txt o2.txt
echo "all done"
