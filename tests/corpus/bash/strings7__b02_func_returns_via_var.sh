#!/bin/bash
make_greet() {
    local name="$1"
    greeting="Hi, $name!  "
}
make_greet "Ann Lee"
echo "[$greeting]"
make_greet "$greeting"
echo "[$greeting]"
