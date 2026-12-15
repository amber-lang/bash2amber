#!/bin/bash
tpl="Hello NAME, you are AGE"
for pair in "NAME:Ann" "AGE:30"; do
  key=${pair%%:*}
  val=${pair#*:}
  tpl=${tpl/$key/$val}
done
echo "$tpl"
s="a.b.c"
echo "${s//./-}"
echo "${s//\./+}"
