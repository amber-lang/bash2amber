#!/bin/bash
v="  42  "
if [ "$v" -eq 42 ]; then echo "eq42"; else echo "not42"; fi
w="042"
if [[ $w == 42 ]]; then echo "str eq"; else echo "str neq"; fi
if (( w == 42 )); then echo "arith eq"; fi
