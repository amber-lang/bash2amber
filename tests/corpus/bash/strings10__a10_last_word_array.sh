#!/bin/bash
sentence="  many   spaces  here  "
read -ra words <<< "$sentence"
echo "${#words[@]}: ${words[*]}"
echo "last: ${words[${#words[@]}-1]}"
echo "first: ${words[0]}"
