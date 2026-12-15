#!/bin/bash
IFS=',' read -ra parts <<< "x,,y,z,"
echo "${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done
