#!/bin/bash
parts=(10 20 30)
old=$IFS
IFS=:
echo "joined: ${parts[*]}"
IFS=$old
echo "restored: ${parts[*]}"
IFS=-
echo "dash: ${parts[@]}"
IFS=$' \t\n'
echo "again: ${parts[*]}"
