#!/bin/bash
a=(p q r)
a[7]=x
a+=(t)
echo "${!a[*]}"
