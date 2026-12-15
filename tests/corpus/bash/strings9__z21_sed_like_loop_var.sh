#!/bin/bash
text="foo=1;bar=22;baz=333"
IFS=';' read -ra pairs <<< "$text"
for p in "${pairs[@]}"; do
  k=${p%=*}; v=${p#*=}
  printf '%-5s|%4s|\n' "$k" "$v"
done
