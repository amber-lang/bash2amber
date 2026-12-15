#!/bin/bash
function show {
  echo "args=$#"
  echo "first=$1"
}
function other
{
  show "$@" extra
}
other one two
