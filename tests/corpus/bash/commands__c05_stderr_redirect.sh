#!/bin/bash
ls /definitely/not/here 2>/dev/null
echo "status=$?"
ls /definitely/not/here 2> err.log || true
cat err.log > /dev/null
echo "logged=$(wc -c < err.log | tr -d ' ')"
rm -f err.log
