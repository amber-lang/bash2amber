#!/bin/bash
f() { echo "to stdout"; echo "to stderr" >&2; }
f &> combined.txt
echo "content:"
cat combined.txt
f 2>/dev/null
echo "exit=$?"
