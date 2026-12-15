#!/bin/bash
maybe() { if [ "$1" = yes ]; then echo "value"; fi; }
r=$(maybe no)
if [ -z "$r" ]; then echo "empty result"; fi
if [ -n "$(maybe yes)" ]; then echo "nonempty result"; fi
for t in $(maybe no) $(maybe yes); do echo "tok=$t"; done
