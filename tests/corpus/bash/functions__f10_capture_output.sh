#!/bin/bash
make_name() {
  echo "user_$1"
}
name=$(make_name 42)
echo "got: $name"
echo "inline: $(make_name 7)"
