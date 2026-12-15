#!/bin/bash
state=idle
while :; do
  read -r cmd <<< "$state"
  case $state in
    idle) state=run ;;
    run) state=pause ;;
    pause) state=stop ;;
    stop) echo "halt"; break ;;
  esac
  echo "now $state (cmd=$cmd)"
done
echo "exit state=$state"
