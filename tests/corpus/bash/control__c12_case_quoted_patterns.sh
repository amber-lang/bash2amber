#!/bin/bash
v="hello world"
case "$v" in
  "hello world") echo "exact quoted" ;;
  *) echo "no" ;;
esac
p='*.sh'
case "file.sh" in
  $p) echo "glob var matched" ;;
  *) echo "no match" ;;
esac
case "a*b" in
  "a*b") echo "literal star" ;;
  a*b) echo "glob" ;;
esac
