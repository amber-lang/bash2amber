#!/bin/bash
report() {
  local host=box1
  cat <<REPORT
host: $host
files: $(ls -1 /dev/null | wc -l)
time-less: ok
REPORT
}
report | sed 's/:/ ->/'
