#!/bin/bash
p='*.sh'
s='a*b*c'
echo "${s//\*/-}"
echo "${s//\*/}"
echo "${p}" "$p"
case "x*y" in *'*'*) echo star ;; esac
echo "${s#*\*}" "${s%\*c}"
