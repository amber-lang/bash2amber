#!/bin/bash
get_name() { echo "$1"; }
name=$(get_name "")
echo "name=${name:-anonymous}"
greeting="Hi ${name:+, $name}"
echo "$greeting"
echo "${undefined_var:-x}${undefined_var:+y}"
