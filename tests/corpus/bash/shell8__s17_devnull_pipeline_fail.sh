#!/bin/bash
out=$(ls /no/such/dir_zz 2>/dev/null | sort)
echo "out=[$out]"
ls /no/such/dir_zz 2>/dev/null || echo "ls failed"
cat /no/such/file_zz 2>/dev/null; echo "rc=$?"
