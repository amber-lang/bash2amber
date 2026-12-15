#!/bin/bash
pat='^[A-Z]{3}-[0-9]+$'
for id in ABC-12 abc-12 XYZ-7; do
  if [[ $id =~ $pat ]]; then echo "valid $id"; else echo "invalid $id"; fi
done
