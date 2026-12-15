#!/bin/bash
f2() { local s="deep"; echo "f2:$s"; }
f1() { local s="mid"; f2; echo "f1:$s"; }
s="top"
f1
echo "top:$s"
