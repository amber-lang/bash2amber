#!/bin/bash
q=()
if [ ${#q[@]} -eq 0 ]; then echo empty; fi
q+=(a)
if [ ${#q[@]} -eq 1 ] && [ -n "${q[0]}" ]; then echo one; fi
q+=("")
echo "len=${#q[@]} first=[${q[0]}] second=[${q[1]}]"
