#!/bin/bash
printf 'ccc\na\nbb\n' | awk '{ print length($0) "\t" $0 }' | sort -n | cut -f2
