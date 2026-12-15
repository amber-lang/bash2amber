#!/bin/bash
d=$(mktemp -d)
rmdir "$d"
echo "rc=$?"
ls -d "$d" 2>/dev/null || echo gone
