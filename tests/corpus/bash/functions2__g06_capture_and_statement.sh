#!/bin/bash
greet() {
  echo "hello $1"
}
greet one
v=$(greet two)
echo "captured: $v"
greet three
echo "end"
