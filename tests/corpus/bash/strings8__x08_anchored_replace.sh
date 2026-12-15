#!/bin/bash
path="/usr/local/bin/tool"
echo "${path/#\/usr/OPT}"
echo "${path/%tool/app}"
s="xx xx xx"
echo "${s//x/y}" "${s/#xx/Q}" "${s/%xx/Z}"
