#!/bin/bash
gen() { echo one; echo two; }
mapfile -t got < <(gen)
echo "got ${#got[@]}: ${got[*]}"
