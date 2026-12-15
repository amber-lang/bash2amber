#!/bin/bash
s='Hello, World! 123'
echo "$s" | tr -d '[:punct:][:digit:]'
echo "$s" | tr -cd '[:alpha:]\n' | tr 'A-Z' 'a-z'
echo "$s" | tr -s ' ' '_'
