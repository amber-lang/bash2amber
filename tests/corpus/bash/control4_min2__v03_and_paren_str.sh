#!/bin/bash
s=a
[[ $s == a && ( $s == b || $s == a ) ]]; echo "x=$?"
