#!/bin/bash
ls /nope_zzz &>/dev/null
echo "rc=$?"
echo visible &> /dev/null
echo "after"
