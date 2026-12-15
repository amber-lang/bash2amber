#!/bin/bash
a=foo
s='single'"double $a"\ esc$'\x41'"$(echo cmd)"
echo "$s"
t=pre"fix"-"${a}"'-post'
echo "$t"
echo "$a""$a"'$a'
