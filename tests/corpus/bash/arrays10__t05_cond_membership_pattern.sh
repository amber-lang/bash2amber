#!/bin/bash
allowed=(read write exec)
check() {
  if [[ " ${allowed[*]} " == *" $1 "* ]]; then
    echo "$1: yes"
  else
    echo "$1: no"
  fi
}
check write
check delete
check exec
check re
