#!/bin/bash
select opt in apple banana cherry; do
  case $opt in
    banana) echo "picked banana ($REPLY)"; break ;;
    *) echo "other: [$REPLY]"; ;;
  esac
done <<< "1
2"
echo "end"
