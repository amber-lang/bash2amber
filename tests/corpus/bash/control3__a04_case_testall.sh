#!/bin/bash
v=hello
case $v in
  h*) echo "h-match" ;;&
  *l*) echo "has-l" ;;&
  hello) echo "exact" ;;&
  x*) echo "never" ;;
  *) echo "star" ;;
esac
case "a b" in
  "a b") echo "quoted ok";;
esac
