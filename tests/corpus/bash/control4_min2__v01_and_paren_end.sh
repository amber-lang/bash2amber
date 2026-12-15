#!/bin/bash
a=3
[[ $a -gt 2 && ( $a -eq 3 ) ]]; echo "x=$?"
