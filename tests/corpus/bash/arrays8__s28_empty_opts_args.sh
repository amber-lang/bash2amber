#!/bin/bash
argv() { echo "$# args"; for x in "$@"; do echo "[$x]"; done; }
o=()
o+=("")
o+=(-k "")
argv "${o[@]}" tail
argv "${o[@]:1}"
