#!/bin/bash
a=(p q r)
b=("${a[@]}")
b[1]=Q
same() {
  local -a x=("${!1}") y=("${!2}")
  [ "${#x[@]}" -eq "${#y[@]}" ] || return 1
  local i
  for i in "${!x[@]}"; do [ "${x[i]}" = "${y[i]}" ] || return 1; done
  return 0
}
if same a b; then echo same; else echo differ; fi
c=("${a[@]}")
if same a c; then echo same; else echo differ; fi
