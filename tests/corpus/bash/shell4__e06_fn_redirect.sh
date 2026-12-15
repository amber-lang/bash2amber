#!/bin/bash
emit() {
  echo "out: $1"
  echo "err: $1" >&2
}
emit one > fo.txt 2> fe.txt
emit two >> fo.txt 2>> fe.txt
cat fo.txt
cat fe.txt
