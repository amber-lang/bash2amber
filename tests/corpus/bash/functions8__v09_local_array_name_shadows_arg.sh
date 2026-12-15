#!/bin/bash
second() {
  set -- x y z
  local 1st=$1
  echo "2nd=$2 n=$#"
  echo "first=$1"
}
second a b
