#!/bin/bash
set -- a b c d e f
k=2
shift $(( k ))
echo "$1 $#"
shift $(( $# - 2 ))
echo "$* $#"
