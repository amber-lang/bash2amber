#!/bin/bash
case $- in
  *e*) echo "errexit on" ;;
  *) echo "errexit off" ;;
esac
set -eu
case $- in *e*) echo "now e";; esac
