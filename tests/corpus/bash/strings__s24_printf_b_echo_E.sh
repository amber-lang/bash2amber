#!/bin/bash
printf '%b\n' 'a\tb\nc'
echo -E 'no\tescape'
printf '%s\n' "$(printf 'x%.0s' 1 2 3)"
