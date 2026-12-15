#!/bin/bash
f() { echo x; }
case $(f "$1") in
  x) echo yes ;;
esac
