#!/bin/bash
! grep -q zzz <<< "abc"; echo "neg1=$?"
! [ 1 -eq 2 ]; echo "neg2=$?"
if ! [[ "abc" =~ ^a ]]; then echo bad; else echo good; fi
! echo x | grep -q y && echo "neg-pipe-ok"
! false; echo "neg3=$?"
