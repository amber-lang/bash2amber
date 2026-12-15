#!/bin/bash
pat1='*.log'
pat2='err?'
for f in app.log err1 notes.txt; do
  case $f in
    $pat1|$pat2) echo "match $f" ;;
    *.txt|*.md) echo "doc $f" ;;
    *) echo "none $f" ;;
  esac
done
