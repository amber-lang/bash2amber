#!/bin/bash
mkresult() {
  printf -v "$1" '%s-%s' "$2" "$3"
}
mkresult res alpha beta
echo "res=$res"
mkresult other x y
echo "other=$other"
