#!/bin/bash
s="Hello, World 42"
echo "$s" | tr 'a-zA-Z' 'n-za-mN-ZA-M'
echo "$s" | tr -d '[:punct:]'
echo "$s" | tr -s ' ' '_'
