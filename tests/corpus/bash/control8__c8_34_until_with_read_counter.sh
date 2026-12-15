#!/bin/bash
queue="job1 job2 SKIP job3 HALT job4"
set -- $queue
done_n=0
until [ $# -eq 0 ]; do
  j=$1; shift
  [ "$j" = SKIP ] && continue
  [ "$j" = HALT ] && break
  done_n=$((done_n+1))
  echo "ran $j"
done
echo "done=$done_n left=$#"
