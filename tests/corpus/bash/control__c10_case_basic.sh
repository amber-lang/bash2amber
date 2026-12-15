#!/bin/bash
for opt in start stop restart status foo; do
  case "$opt" in
    start|begin)
      echo "starting" ;;
    stop)
      echo "stopping" ;;
    re*)
      echo "restart-like" ;;
    *)
      echo "unknown: $opt" ;;
  esac
done
