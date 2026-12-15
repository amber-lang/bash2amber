#!/bin/bash
a=3
[[ ( $a -eq 3 ) && $a -gt 2 ]]; echo "x=$?"
