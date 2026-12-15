#!/bin/bash
read -r -a parts <<< "  alpha   beta	gamma  "
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
