#!/bin/bash
printf 'a\\nb c\n' | while read line; do echo "raw=[$line]"; done
printf 'a\\nb c\n' | while read -r line; do echo "r=[$line]"; done
