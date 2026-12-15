#!/bin/bash
classify() {
  case ${1:-} in
    "") echo "empty";;
    *[!0-9]*) echo "text:$1";;
    *) echo "num:$1";;
  esac
}
classify ""
classify 42
classify "4x"
classify
