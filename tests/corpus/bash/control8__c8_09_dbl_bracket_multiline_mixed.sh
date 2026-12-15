#!/bin/bash
name="report_2024.csv"
size=120
if [[ $name == *.csv ]] &&
   [[ $size -gt 100 ]] ||
   [[ $name == *.txt ]]
then
  echo "match A"
fi
if [[ ! $name =~ ^rep ]]; then
  echo "no rep"
elif [[ $name =~ ^(rep)_([0-9]+) ]]; then
  echo "rep ${BASH_REMATCH[2]}"
fi
