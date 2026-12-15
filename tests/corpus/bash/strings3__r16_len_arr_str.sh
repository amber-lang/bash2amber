#!/bin/bash
words=(one three seven)
s="${words[*]}"
echo "${#s}"
echo "${#words[@]} ${#words[1]}"
echo "${#words[@]}:${words[-1]}"
