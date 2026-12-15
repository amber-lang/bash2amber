#!/bin/bash
s='C:\dir\$x'
echo "${s//\\/\/}"
echo "${s//\$/D}"
t='a$b'
echo "${t//\$/\$\$}"
