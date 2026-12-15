#!/bin/bash
x=7
if [ "$x" -lt 5 ]; then
  kind=small
elif kind=$(echo medium) && [ "$kind" = medium ]; then
  echo "medium via $kind"
elif [ "$kind" = large ]; then
  echo never
fi
echo "kind=$kind"
