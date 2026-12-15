#!/bin/bash
s=a
[[ $s == b || ( $s == a ) ]]; echo "x=$?"
