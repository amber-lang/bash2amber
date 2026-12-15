#!/bin/bash
name='O"Brien'
title="The \$5 'Bill'"
line="$name|$title|${name//\"/\\\"}"
echo "$line"
IFS='|' read -r a b c <<< "$line"
echo "$a ## $b ## $c"
