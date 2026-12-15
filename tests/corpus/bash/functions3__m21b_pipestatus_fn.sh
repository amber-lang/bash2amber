#!/bin/bash
f() { return 4; }
f | cat
echo "ps=${PIPESTATUS[0]}"
