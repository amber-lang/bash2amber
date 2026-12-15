#!/bin/bash
cfg='# comment
key1 = value one
   
key2=two
'
while IFS='=' read -r k v; do
  case "$k" in
    ''|\#*) continue ;;
  esac
  k=${k// /}; v=${v# }
  echo "[$k]=[$v]"
done <<< "$cfg"
