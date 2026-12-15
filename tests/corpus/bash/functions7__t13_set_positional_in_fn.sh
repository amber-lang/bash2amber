#!/bin/bash
reset_args() {
  set -- x y z
  echo "inside: $# $*"
}
set -- a b
reset_args
echo "outside: $# $*"
