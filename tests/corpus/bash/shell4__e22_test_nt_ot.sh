#!/bin/bash
echo old > older.txt
sleep 1
echo new > newer.txt
if [ newer.txt -nt older.txt ]; then echo "newer is newer"; fi
if [ older.txt -ot newer.txt ]; then echo "older is older"; fi
if [ missing.txt -nt older.txt ]; then echo "bad"; else echo "missing not newer"; fi
