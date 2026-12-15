#!/bin/bash
printf -v hdr '%-5s|%s' id name
printf '%s\n' "$hdr"
printf -v row '%05d:%s' 42 "x y"
echo "$row"
printf '%s\n' "${#row}"
