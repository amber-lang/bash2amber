#!/bin/bash
text=$'one\ntwo\nthree\nfour\nfive'
sed -n '2,4p' <<< "$text"
echo "---"
sed 's/^/> /' <<< "$text" | tail -n 2
