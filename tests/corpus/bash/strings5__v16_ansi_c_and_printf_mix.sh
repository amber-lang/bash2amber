#!/bin/bash
s=$'bell\there\x21 \101\\'
printf '%s|\n' "$s"
printf '%q\n' "$s"
printf '%s\n' $'a\\nb'
