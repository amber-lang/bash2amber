#!/bin/bash
countdown() {
  echo "$1"
  if [ "$1" -gt 0 ]; then
    countdown $(( $1 - 1 ))
  fi
}
countdown 4
