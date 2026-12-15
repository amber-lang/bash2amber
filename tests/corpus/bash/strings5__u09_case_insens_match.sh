#!/bin/bash
shopt -s nocasematch
for s in Hello HELLO hElLo world; do
  case "$s" in
    hello) echo "$s matches" ;;
    *) echo "$s no" ;;
  esac
done
if [[ "FOO.txt" == *.TXT ]]; then echo yes; fi
