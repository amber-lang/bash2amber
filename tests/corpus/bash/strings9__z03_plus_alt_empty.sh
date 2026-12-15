#!/bin/bash
flag=""
name=bob
echo "[${flag:+-f $flag}]" "[${name:+-n $name}]"
