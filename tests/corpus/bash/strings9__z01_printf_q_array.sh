#!/bin/bash
args=("hello world" "a'b" 'x$y')
printf '%q\n' "${args[@]}"
