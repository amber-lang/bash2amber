#!/bin/bash
set -- -v -o out.txt file1 file2
verbose=0 out=""
while getopts "vo:" opt; do
  case $opt in
    v) verbose=1 ;;
    o) out=$OPTARG ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
echo "v=$verbose o=$out files=$#:$1,$2"
