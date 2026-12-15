#!/bin/bash
ls() {
  echo "fake ls: $*"
}
pwd() {
  echo "/fake/path"
}
ls -la /tmp
pwd
