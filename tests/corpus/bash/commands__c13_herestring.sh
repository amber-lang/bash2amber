#!/bin/bash
read -r a b <<< "hello world"
echo "$b $a"
tr 'o' '0' <<< "foo boo"
