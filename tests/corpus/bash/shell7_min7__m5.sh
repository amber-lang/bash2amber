#!/bin/bash
x="$(echo xyz | sed "s|x|Q|")"
echo "$x"
