#!/bin/bash
for c in 7 x _ A 42 ; do
  case $c in
    [[:digit:]]) echo "$c digit" ;;
    [[:upper:]]) echo "$c upper" ;;
    [0-9][0-9]) echo "$c two-digit" ;;
    [[:alpha:]]|_) echo "$c alpha-or-underscore" ;;
  esac
done
