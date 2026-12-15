#!/bin/bash
printf 'a\nb\nc\nd\n' | sed -e '2,3d' -e 's/a/A/' -e '$a\' -e 'END'
printf 'k=v\n' | sed 's/\(.*\)=\(.*\)/\2=\1/'
