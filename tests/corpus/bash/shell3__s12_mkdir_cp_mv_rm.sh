#!/bin/bash
mkdir -p base/a/b/c
echo data > base/a/file.txt
cp -r base copy
mv copy/a/file.txt copy/moved.txt
rm -f copy/moved.txt nothing_here
ls -R copy | head -20
test -d copy/a/b && echo "dir ok"
