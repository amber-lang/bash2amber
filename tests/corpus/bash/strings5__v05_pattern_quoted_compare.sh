#!/bin/bash
s='a*'
if [[ $s == "a*" ]]; then echo quoted-literal; fi
if [[ abc == "$s" ]]; then echo bad; else echo ok-no; fi
if [[ abc == a* ]]; then echo glob-yes; fi
p='a?c'
[[ abc == $p ]] && echo var-glob || echo var-nomatch
[[ abc == "$p" ]] && echo quoted-glob || echo quoted-nomatch
