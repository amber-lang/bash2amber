#!/bin/bash
text="Programming in Bash is Fun, isn't it?"
count=0
vowels=aeiouAEIOU
for (( i=0; i<${#text}; i++ )); do
  ch=${text:i:1}
  case "$vowels" in
    *"$ch"*) (( count++ )) ;;
  esac
done
echo "vowels: $count"
stripped=${text//[^aeiouAEIOU]/}
echo "stripped: $stripped ${#stripped}"
