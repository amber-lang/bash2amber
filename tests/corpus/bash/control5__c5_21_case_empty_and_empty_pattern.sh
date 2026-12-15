#!/bin/bash
for v in "" x "  "; do
  case $v in
    "") echo "empty" ;;
    x|"") echo "x-or-empty" ;;
    *) echo "other [$v]" ;;
  esac
done
unset u
case ${u:-} in ""|nil) echo "unset->empty" ;; esac
