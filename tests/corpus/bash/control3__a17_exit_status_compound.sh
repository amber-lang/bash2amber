#!/bin/bash
{ true; false; }; echo "grp=$?"
( true; false ); echo "sub=$?"
if { false; }; then echo y; else echo "ifgrp=$?"; fi
while false; do :; done; echo "while=$?"
for i in; do :; done; echo "for-empty=$?"
case x in y) ;; esac; echo "case-nomatch=$?"
[[ -n "" ]]; echo "dbl=$?"
