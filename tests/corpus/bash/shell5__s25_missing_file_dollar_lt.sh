#!/bin/bash
data=$(< nosuch.txt)
echo "status=$? data=[$data]"
if [ ! -r nosuch.txt ]; then echo "unreadable"; fi
