#!/bin/bash
get_val() {
  local __out=${1:-RESULT}
  printf -v "$__out" '%s' "computed"
}
get_val
echo "RESULT=$RESULT"
get_val MYVAR
echo "MYVAR=$MYVAR"
