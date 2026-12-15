#!/bin/bash
names=()
names+=("Ann Lee")
names+=("O'Neil")
names+=(plain)
for n in "${names[@]}"; do printf '<%s>' "$n"; done; echo
echo "${names[@]//e/E}"
