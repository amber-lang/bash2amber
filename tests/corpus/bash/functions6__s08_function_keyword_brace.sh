#!/bin/bash
function greet {
  echo "hi $1"
}
function shout() {
  echo "HI $1"
}
greet bob
shout bob
