#!/bin/bash
join() {
  local IFS=,
  echo "$*"
  echo "$@"
}
join a b "c d"
