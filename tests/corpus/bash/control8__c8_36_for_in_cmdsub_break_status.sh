#!/bin/bash
first=$(for x in p q r; do [ "$x" = q ] && break; echo "$x"; done)
echo "first=$first"
second=$(while true; do echo hi; break; done; echo "rc=$?")
echo "$second"
