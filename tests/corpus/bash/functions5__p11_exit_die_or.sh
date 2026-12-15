#!/bin/bash
die() {
  echo "fatal: $*" >&2
  exit 3
}
need() {
  [ -n "$1" ] || die "missing value for $2"
  echo "ok $2=$1"
}
need hello greeting
need "" name
echo "not reached"
