#!/bin/bash
f() { echo x; }
case $(f) in
  x) echo yes ;;
  *) echo no ;;
esac
