#!/bin/bash
unset v
echo "${v:-$(echo fallback text)}"
w=""
echo "${w:-"quoted $(printf '%s' 'x')"}"
