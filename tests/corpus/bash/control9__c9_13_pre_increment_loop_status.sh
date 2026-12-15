#!/bin/bash
i=0
while (( ++i < 4 )); do echo "i=$i"; done
echo "after i=$i status=$?"
j=0
while (( j++ < 2 )); do echo "j=$j"; done
echo "j=$j"
