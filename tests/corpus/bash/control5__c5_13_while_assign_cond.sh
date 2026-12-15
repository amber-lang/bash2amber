#!/bin/bash
lines=$'alpha\nbeta\n\ngamma'
i=0
while line=$(echo "$lines" | sed -n "$((i+1))p") && [ -n "$line" ]; do
  i=$((i+1))
  echo "$i:$line"
done
echo "stopped at i=$i line=[$line]"
