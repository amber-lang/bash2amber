#!/bin/bash
for pkg in $(printf 'core\nnet\nui\n'); do
  case $pkg in
    net) echo "skip $pkg"; continue ;;
    ui) echo "stop at $pkg"; break ;;
  esac
  echo "build $pkg"
done
echo "last=$pkg"
