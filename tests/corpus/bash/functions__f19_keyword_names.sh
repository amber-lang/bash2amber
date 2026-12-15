#!/bin/bash
len() {
  echo "len of $1 is ${#1}"
}
status() {
  echo "status: $1"
}
echo_it() {
  echo "$*"
}
len hello
status ok
echo_it a b c
