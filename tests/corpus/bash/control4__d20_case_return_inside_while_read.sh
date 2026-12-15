#!/bin/bash
parse() {
  while IFS=: read -r key val; do
    case $key in
      name) name=$val ;;
      stop) return 7 ;;
      skip) continue ;;
      *) echo "unk:$key" ;;
    esac
    echo "got $key"
  done
  return 0
}
printf '%s\n' name:bob skip:x foo:1 stop:now name:never > conf.txt
parse < conf.txt
echo "rc=$? name=$name"
