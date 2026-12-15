#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
fds=()
for i in 1 2 3; do
  exec {fd}> "f$i.txt"
  fds+=("$fd")
done
for fd in "${fds[@]}"; do echo "to $fd" >&"$fd"; done
for fd in "${fds[@]}"; do exec {fd}>&-; done
cat f1.txt f2.txt f3.txt
cd /; rm -rf "$d"
