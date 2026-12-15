#!/bin/bash
f() { echo x; }
case $(f) in
  x) echo yes ;;
esac
