#!/bin/bash
IFS=: read -r a b <<< "x:y"
echo "[$b]"
