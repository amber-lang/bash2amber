#!/bin/bash
parts=(usr local bin)
(
  IFS=/
  echo "/${parts[*]}"
)
IFS=:
echo "${parts[*]}"
IFS=$' \t\n'
echo "${parts[*]}"
