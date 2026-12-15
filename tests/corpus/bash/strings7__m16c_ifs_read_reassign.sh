#!/bin/bash
IFS=: read -r a b <<< "x:y"
b="new $b"
echo "[$b]"
