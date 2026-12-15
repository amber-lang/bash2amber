#!/bin/bash
s=a
[[ ! -n $s && ( $s == x ) ]]; echo "x=$?"
