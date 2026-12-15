#!/bin/bash
a=(1 2 3)
b=(1 2 3)
c=(1 2 4)
same() {
  local x=("${!1}") y=("${!2}")
  [[ "${x[*]}" == "${y[*]}" ]] && echo "$1 == $2" || echo "$1 != $2"
}
same a b
same a c
