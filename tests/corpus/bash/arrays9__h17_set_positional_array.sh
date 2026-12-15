#!/bin/bash
arr=(one "two three")
set -- "${arr[@]}"
echo "$#"
echo "$2"
