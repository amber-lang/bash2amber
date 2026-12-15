#!/bin/bash
hits=($(compgen -W "apple banana avocado cherry" -- a))
echo "${#hits[@]}: ${hits[*]}"
