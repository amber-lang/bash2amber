#!/bin/bash
readonly LIMIT=10
echo "limit is $LIMIT"
readonly -p | grep -c LIMIT
