#!/bin/bash
emit() { for i in 1 2 3 4; do echo "item$i"; done; }
emit | grep -v 2 | while read -r item; do
  echo "got $item"
done
emit | wc -l
