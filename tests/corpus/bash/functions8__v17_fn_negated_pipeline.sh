#!/bin/bash
gen() { printf '%s\n' a b c; }
has_b() { grep -q b; }
if ! gen | has_b; then echo "no b"; else echo "has b"; fi
! gen | has_b && echo "bang-ok"
