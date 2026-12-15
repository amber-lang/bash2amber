#!/bin/bash
mkdir -p gdir
touch gdir/a.txt gdir/b.txt gdir/c.log
p='gdir/*.txt'
echo "$p"
echo $p
echo "gdir/*.log"
echo gdir/*.log
