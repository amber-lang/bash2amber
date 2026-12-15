#!/bin/bash
words="one,two,three"
show() {
  local IFS=,
  set -- $1
  echo "count=$#"
  echo "2nd=$2"
}
show "$words"
IFS=" " 
show "$words"
