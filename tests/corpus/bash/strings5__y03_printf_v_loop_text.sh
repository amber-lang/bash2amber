#!/bin/bash
for w in foo "bar baz"; do
  printf -v tmp '<%s>' "$w"
  out+=$tmp
done
echo "$out"
printf '%s\n' "${out@Q}"
