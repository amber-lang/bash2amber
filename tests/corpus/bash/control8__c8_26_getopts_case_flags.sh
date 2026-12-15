#!/bin/bash
set -- -a -b val -c extra
while getopts "ab:c" opt; do
  case $opt in
    a) echo "A" ;;
    b) echo "B=$OPTARG" ;;
    c) echo "C"; continue ;;
    \?) echo "bad"; break ;;
  esac
  echo "after $opt"
done
echo "optind=$OPTIND"
shift $((OPTIND - 1))
echo "left: $*"
