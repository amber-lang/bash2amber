#!/bin/bash
set_result() {
  local -n target=$1
  target="value-from-$2"
}
set_result RES alpha
echo "RES=$RES"
caller() {
  local out
  set_result out beta
  echo "out=$out"
}
caller
