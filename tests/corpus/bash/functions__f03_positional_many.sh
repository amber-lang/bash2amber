#!/bin/bash
show() {
  echo "count=$#"
  echo "1=$1 2=$2 3=$3"
  echo "all=$*"
}
show a b c
show x
show
