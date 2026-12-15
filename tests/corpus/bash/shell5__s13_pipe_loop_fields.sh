#!/bin/bash
printf 'web 10 ok\ndb 3 fail\ncache 7 ok\n' | while read -r svc cnt st; do
  printf '%-6s %3d %s\n' "$svc" "$cnt" "$st"
done
