#!/bin/bash
printf 'name size\nfoo 10\nbarbaz 2000\n' | column -t
printf 'a:b:c\nlonger:x:y\n' | column -t -s:
