#!/bin/bash
v=apple
case $v in
  banana) echo "B";;
  *) echo "default $v";;
esac
