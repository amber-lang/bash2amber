#!/bin/bash
msg='a\tb\\n'
printf '%b|\n' "$msg"
printf "%s\n" "${msg@E}"
