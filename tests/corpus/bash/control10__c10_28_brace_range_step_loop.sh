#!/bin/bash
for i in {1..10..3}; do echo -n "$i "; done; echo
for c in {a..e}; do [[ $c == c ]] && continue; echo -n "$c"; done; echo
for i in {5..1}; do (( i % 2 == 0 )) || continue; echo "odd-skip $i"; done
