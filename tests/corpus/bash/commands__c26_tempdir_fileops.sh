#!/bin/bash
work=$(mktemp -d)
cd "$work" || exit 1
mkdir -p a/b/c
touch a/b/c/file1.txt a/file2.txt
cp a/file2.txt a/copy.txt
mv a/copy.txt a/moved.txt
ls a
ls a/b/c
rm -rf a
[ -e a ] && echo "still there" || echo "removed"
cd /
rm -rf "$work"
