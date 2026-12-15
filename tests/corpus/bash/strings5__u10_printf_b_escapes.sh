#!/bin/bash
s='a\tb\nc\\d'
printf '%b\n' "$s"
printf '%s\n' "$s"
printf '%b|%b\n' 'x\x41y' '\101'
