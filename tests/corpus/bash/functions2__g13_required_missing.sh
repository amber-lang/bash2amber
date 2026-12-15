#!/bin/bash
must() {
  echo "a=${1:?missing a}"
  echo "b=${2:?missing b}"
}
must x y
must x
echo "unreachable"
