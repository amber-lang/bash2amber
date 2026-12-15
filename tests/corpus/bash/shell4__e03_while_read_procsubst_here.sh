#!/bin/bash
while IFS=: read -r user _ uid _; do
  echo "$user -> $uid"
done <<< "root:x:0:0
daemon:x:1:1
bob:x:1000:1000"
