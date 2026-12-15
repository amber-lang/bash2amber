#!/bin/bash
printf 'a.txt\nb.txt\n' | xargs -I{} sh -c 'echo "file: {}"'
printf '1 2 3\n' | xargs -d' ' -n1 echo item:
