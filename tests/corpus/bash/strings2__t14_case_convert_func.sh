#!/bin/bash
shout() {
  local s="$1"
  echo "${s^^}"
}
whisper() {
  local s="$1"
  echo "${s,,}"
}
first() {
  local s="$1"
  echo "${s^}"
}
shout "hello World"
whisper "HELLO World"
first "single"
x=$(shout "mixed Case")
echo "x=$x"
