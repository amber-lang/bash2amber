#!/bin/bash
hay="the quick brown fox"
needle="quick*"
if [[ $hay == *"quick"* ]]; then echo "found1"; fi
if [[ $hay == *$needle ]]; then echo "found2"; else echo "nf2"; fi
if [[ $hay == *"$needle"* ]]; then echo "found3"; else echo "nf3"; fi
