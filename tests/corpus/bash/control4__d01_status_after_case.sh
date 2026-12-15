#!/bin/bash
v=x
case $v in
  x) false ;;
  *) true ;;
esac
echo "case1=$?"
case $v in
  y) echo no ;;
esac
echo "case2=$?"
case $v in
  x) (exit 9) ;;
esac
echo "case3=$?"
