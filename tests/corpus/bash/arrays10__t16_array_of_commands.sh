#!/bin/bash
cmds=("echo one" "printf '%s\n' two" "echo three")
for c in "${cmds[@]}"; do
  eval "$c"
done
