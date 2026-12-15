#!/bin/bash
if [ -n "$1" ]; then name=$1; fi
echo "name=[${name:-anon}]"
