#!/bin/bash
echo first | tee t.txt >/dev/null
echo second | tee -a t.txt
cat t.txt
