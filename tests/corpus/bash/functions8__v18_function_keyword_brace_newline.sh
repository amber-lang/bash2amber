#!/bin/bash
function greet_user
{
  local who="$1"
  echo "hi $who"
}
function   farewell () {
  echo "bye $1"
}
greet_user kim
farewell kim
