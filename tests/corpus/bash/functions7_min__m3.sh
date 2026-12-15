#!/bin/bash
k() {
  case "$1" in
    *.sh) echo script ;;
    *) echo unknown ;;
  esac
}
echo "$(k a)"
