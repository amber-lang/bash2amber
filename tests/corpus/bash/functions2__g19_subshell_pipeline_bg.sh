#!/bin/bash
gen() {
  echo "$1-1"
  echo "$1-2"
}
( gen sub )
gen pipe | tr a-z A-Z | sort -r
gen bg &
wait
echo "done"
