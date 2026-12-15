#!/bin/bash
set -- $(printf '%s ' one two three)
echo "$# args, last=$3"
set -- $(echo "a:b:c" | tr ':' ' ')
echo "$2"
