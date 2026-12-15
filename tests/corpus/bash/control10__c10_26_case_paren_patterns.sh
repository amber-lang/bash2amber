#!/bin/bash
for opt in -a --all -x help; do
  case $opt in
    (-a|--all) echo "all" ;;
    (-x) echo "x" ;;
    (help|-h) echo "usage" ;;
    (*) echo "?" ;;
  esac
done
