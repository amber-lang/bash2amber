#!/bin/bash
cat > cmds.txt <<'IN'
start
stop
status extra
bogus
IN
while read -r cmd arg; do
  case "$cmd" in
    start|stop) echo "action $cmd";;
    status) echo "status with ${arg:-none}"; continue;;
    *) echo "unknown $cmd"; break;;
  esac
  echo "post $cmd"
done < cmds.txt
echo "lines done"
