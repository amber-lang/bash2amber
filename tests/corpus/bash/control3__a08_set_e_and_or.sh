#!/bin/bash
set -e
false || echo "recovered"
false && echo "skipped"
echo "still alive"
if false; then echo x; fi
echo "after if"
false
echo "never"
