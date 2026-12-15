#!/bin/bash
delay=1
attempt=0
ok_on=4
while :; do
  attempt=$((attempt + 1))
  if (( attempt == ok_on )); then
    echo "success at $attempt delay=$delay"
    break
  fi
  echo "fail $attempt, next delay $delay"
  delay=$((delay * 2))
  if (( delay > 6 )); then
    echo "delay cap"
    delay=6
  fi
done
echo "attempts=$attempt"
