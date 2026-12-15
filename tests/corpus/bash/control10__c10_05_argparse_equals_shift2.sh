#!/bin/bash
name="" count=1 flags=()
while (( $# )); do
  case $1 in
    --name=*) name=${1#*=} ;;
    --count) count=$2; shift ;;
    -f|--force) flags+=("force") ;;
    --) shift; break ;;
    -*) echo "bad option: $1" >&2; exit 2 ;;
    *) break ;;
  esac
  shift
done
echo "name=$name count=$count flags=${flags[*]:-none} rest=$*"
