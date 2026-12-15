#!/bin/bash
unset maybe
set_val=""
if [[ -v maybe ]]; then echo "maybe set"; else echo "maybe unset"; fi
if [[ -v set_val ]]; then echo "set_val declared"; fi
for name in maybe set_val; do
  if [[ -z ${!name+x} ]]; then echo "$name: no"; else echo "$name: yes"; fi
done
[[ -z ${maybe:-} ]] && echo "empty-or-unset"
