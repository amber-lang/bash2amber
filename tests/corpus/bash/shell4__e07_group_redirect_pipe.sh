#!/bin/bash
{
  echo "line b"
  echo "line a"
  echo "line c"
} | sort > sorted.txt
cat sorted.txt
{ echo err1; echo err2; } 2>&1 >/dev/null | wc -l
