#!/bin/bash
list_names() {
  printf '%s\n' banana apple cherry | sort | head -n 2
}
result=$(list_names | tr '\n' ' ')
echo "result=[$result]"
count=$(list_names | wc -l)
echo "count=$((count * 10))"
