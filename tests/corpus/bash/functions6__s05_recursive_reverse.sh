#!/bin/bash
rev() {
  local s=$1
  if [ ${#s} -le 1 ]; then
    echo "$s"
    return
  fi
  local rest=${s:1}
  echo "$(rev "$rest")${s:0:1}"
}
rev "abcdef"
rev "x"
rev ""
