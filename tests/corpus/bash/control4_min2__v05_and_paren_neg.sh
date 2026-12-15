#!/bin/bash
s=a
[[ $s == a && ! ( $s == b ) ]]; echo "x=$?"
