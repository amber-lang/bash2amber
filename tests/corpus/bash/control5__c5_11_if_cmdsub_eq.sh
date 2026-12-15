#!/bin/bash
if [ "$(echo hello | tr a-z A-Z)" = "HELLO" ]; then echo upper-ok; fi
if [ "$(printf '')" = "" ]; then echo empty-ok; fi
if [ "$(echo 3)" -gt 2 ]; then echo num-ok; fi
x=`echo  spaced  `
if [ "$x" = "spaced" ]; then echo bt-ok; else echo "bt-no [$x]"; fi
if [ $(echo a b) = "a b" ]; then echo unquoted-ok; else echo unquoted-no; fi
