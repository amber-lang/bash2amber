#!/bin/bash
list_users() { printf '%s\n' carol alice bob; }
mapfile -t users < <(list_users | sort)
echo "${users[*]}"
echo "first=${users[0]} count=${#users[@]}"
