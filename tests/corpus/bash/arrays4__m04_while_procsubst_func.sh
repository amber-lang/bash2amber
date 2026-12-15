#!/bin/bash
gen() { printf '%s\n' x y; }
while read -r l; do echo "[$l]"; done < <(gen)
