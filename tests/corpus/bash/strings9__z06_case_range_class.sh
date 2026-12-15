#!/bin/bash
for c in a Z 5 _ '-'; do
  case $c in
    [a-z]) echo "$c lower";;
    [A-Z]) echo "$c upper";;
    [0-9]) echo "$c digit";;
    *) echo "$c other";;
  esac
done
