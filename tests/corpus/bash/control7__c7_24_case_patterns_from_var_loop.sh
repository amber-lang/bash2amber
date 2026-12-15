#!/bin/bash
pats="a* b?"
for w in apple bx cat; do
  for p in $pats; do
    case $w in
      $p) echo "$w matches $p"; break ;;
    esac
  done
  echo "checked $w p=$p"
done
