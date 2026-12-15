#!/bin/bash
tries=0
attempt() {
  tries=$((tries + 1))
  return $(( tries < 4 ))
}
until attempt; do
  echo "try $tries failed"
done
echo "succeeded after $tries"
