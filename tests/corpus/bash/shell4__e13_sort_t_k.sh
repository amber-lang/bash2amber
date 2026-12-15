#!/bin/bash
cat > paths.txt <<'DATA'
/usr/bin/zip
/etc/hosts
/usr/lib/aaa
/bin/sh
DATA
sort -t/ -k3,3 paths.txt
echo ---
sort -t / -k2 -r paths.txt
