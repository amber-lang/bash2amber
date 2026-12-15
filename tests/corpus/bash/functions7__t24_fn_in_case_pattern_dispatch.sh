#!/bin/bash
suffix() { echo "${1##*.}"; }
handle() {
  case "$(suffix "$1")" in
    tar|gz) echo "archive $1" ;;
    jpg|png) echo "image $1" ;;
    *) echo "plain $1" ;;
  esac
}
for f in a.tar.gz pic.png notes; do handle "$f"; done
