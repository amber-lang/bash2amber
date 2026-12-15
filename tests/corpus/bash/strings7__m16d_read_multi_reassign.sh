#!/bin/bash
read -r a b <<< "x y"
b="new $b"
echo "[$b]"
