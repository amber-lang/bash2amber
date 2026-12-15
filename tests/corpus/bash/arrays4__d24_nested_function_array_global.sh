#!/bin/bash
results=()
collect() {
  results+=("$1")
  helper "$1-h"
}
helper() { results+=("$1"); }
collect one
collect two
printf '%s|' "${results[@]}"; echo
