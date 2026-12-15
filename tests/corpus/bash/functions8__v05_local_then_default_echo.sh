#!/bin/bash
lookup() {
  case $1 in
    red) echo "#f00" ;;
  esac
}
show() {
  local color
  color=$(lookup "$1")
  echo "${color:-none}"
  local other="${color:+set}"
  echo "other=${other:-unset}"
}
show red
show blue
