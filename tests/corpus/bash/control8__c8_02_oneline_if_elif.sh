#!/bin/bash
for x in 1 5 9 12; do
  if [ "$x" -gt 10 ]; then echo "$x big"; elif [ "$x" -gt 4 ]; then echo "$x mid"; else echo "$x small"; fi
done
v=""; if [ -z "$v" ]; then echo empty; fi
