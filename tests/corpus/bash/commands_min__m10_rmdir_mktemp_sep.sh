#!/bin/bash
d=$(mktemp -d)
rmdir "$d"; echo "rc=$?"
rm -rf "$d"
