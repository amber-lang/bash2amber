#!/bin/bash
exec 3>&1
exec > captured.txt
echo "hidden one"
echo "hidden two"
exec 1>&3 3>&-
echo "visible"
while read -r l; do echo "got: $l"; done < captured.txt
