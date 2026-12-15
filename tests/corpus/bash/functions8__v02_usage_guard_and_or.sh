#!/bin/bash
need_args() {
  [ $# -lt 1 ] && { echo "need args" >&2; return 2; }
  echo "got $# args: $*"
}
need_args || echo "rc=$?"
need_args x y || echo "rc=$?"
