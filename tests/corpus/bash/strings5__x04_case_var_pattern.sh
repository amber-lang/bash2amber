#!/bin/bash
pat='foo*'
for s in foobar bar "foo*"; do
  case $s in
    "$pat") echo "literal:$s" ;;
    $pat) echo "glob:$s" ;;
  esac
done
