#!/bin/bash
shopt -s nocasematch
for w in ABC abc AbC xyz; do
  if [[ $w == abc ]]; then echo "$w matches"; else echo "$w no"; fi
done
