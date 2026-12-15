#!/bin/bash
declare -A capital=([France]=Paris [Japan]=Tokyo [Peru]=Lima)
for country in France Japan Peru Spain; do
  if [[ -n ${capital[$country]} ]]; then
    echo "$country -> ${capital[$country]}"
  else
    echo "$country -> unknown"
  fi
done
unset 'capital[Japan]'
echo "remaining ${#capital[@]}"
