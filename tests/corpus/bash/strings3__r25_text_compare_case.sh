#!/bin/bash
for s in Yes yes NO no maybe; do
  case "${s,,}" in
    yes|y) echo "$s: affirm" ;;
    no|n)  echo "$s: deny" ;;
    *)     echo "$s: unknown" ;;
  esac
done
