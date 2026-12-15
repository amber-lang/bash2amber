#!/bin/bash
a=3
[[ ( $a -gt 2 ) || $a -eq 9 ]]; echo "x=$?"
