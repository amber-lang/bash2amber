#!/bin/bash
mkdir -p sub/deep
enter() {
  cd "$1" || return 1
  pwd -P | sed 's#.*/sub#sub#'
}
enter sub/deep
echo "after fn: $(basename "$PWD")"
( cd .. && echo "in subshell: $(basename "$PWD")" )
echo "still: $(basename "$PWD")"
