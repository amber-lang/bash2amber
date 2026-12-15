#!/bin/bash
need_file() {
  local path=${1:?"need a path argument"}
  echo "path=$path"
}
need_file /etc/hostname-ish
need_file ""
echo "after"
