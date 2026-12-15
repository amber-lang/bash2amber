#!/bin/bash
usage() {
  cat >&2 <<EOT
usage: $(basename "$0") [-v] [-n count] NAME
EOT
  exit 2
}
count=1
verbose=0
parse_opts() {
  local opt
  while getopts ":vn:" opt; do
    case $opt in
      v) verbose=1 ;;
      n) count=$OPTARG ;;
      *) usage ;;
    esac
  done
  shift $((OPTIND - 1))
  echo "verbose=$verbose count=$count rest=$*"
}
parse_opts -v -n 4 bob
parse_opts -n 2 -q
echo "not reached"
