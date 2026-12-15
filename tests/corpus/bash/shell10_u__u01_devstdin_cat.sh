#!/bin/bash
echo "piped data" | cat /dev/stdin
echo "to stderr" > /dev/stderr
echo "to fd" >&2
