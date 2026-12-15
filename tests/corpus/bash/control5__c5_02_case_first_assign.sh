#!/bin/bash
for kind in red green blue; do
  case $kind in
    red) hex=ff0000 ;;
    green) hex=00ff00 ;;
  esac
  echo "$kind -> ${hex-missing}"
done
