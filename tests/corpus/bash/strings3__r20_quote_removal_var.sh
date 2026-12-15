#!/bin/bash
q='"quoted"'
echo $q
echo "$q"
eval "echo $q"
s="it's"
echo "$s"
printf '%s\n' "a'b" 'c"d'
