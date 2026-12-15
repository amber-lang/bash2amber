#!/bin/bash
(sleep 0.1; echo "job1 done") &
pid1=$!
(exit 3) &
pid2=$!
wait "$pid2"
echo "rc2=$?"
wait "$pid1"
echo "rc1=$?"
