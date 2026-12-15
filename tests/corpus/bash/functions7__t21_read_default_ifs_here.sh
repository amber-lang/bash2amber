#!/bin/bash
first_and_rest() {
  local first rest
  read -r first rest <<< "$1"
  printf 'first=[%s] rest=[%s]\n' "$first" "$rest"
}
first_and_rest "  one   two  three "
first_and_rest ""
first_and_rest "solo"
