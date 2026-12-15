#!/bin/bash
state=start
until [ "$state" = done ]; do
  case $state in
    start) state=middle ;;
    middle) state=done ;;
  esac
  echo "state=$state"
done
echo "final=$state"
