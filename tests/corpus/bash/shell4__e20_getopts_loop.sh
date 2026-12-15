#!/bin/bash
verbose=0
name=""
while getopts "vn:" opt; do
  case $opt in
    v) verbose=1 ;;
    n) name="$OPTARG" ;;
    *) echo "bad option" ;;
  esac
done
shift $((OPTIND - 1))
echo "verbose=$verbose name=$name rest=$*"
