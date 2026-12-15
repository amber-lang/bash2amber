#!/bin/bash
for v in apple banana cherry 7 zz; do
  case $v in
    apple) echo "A"; ;&
    banana) echo "B"; ;;
    cherry|[0-9]) echo "C-or-digit";& 
    z*) echo "Z-fall";;
    *) echo "default $v";;
  esac
done
