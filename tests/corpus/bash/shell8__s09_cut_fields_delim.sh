#!/bin/bash
passwd='root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr:/usr/sbin/nologin
alice:x:1000:1000:Alice A:/home/alice:/bin/zsh'
printf '%s\n' "$passwd" | cut -d: -f1,7
printf '%s\n' "$passwd" | cut -d: -f5 | cut -c1-5
printf '%s\n' "$passwd" | cut -d: -f3-4 --output-delimiter=,
