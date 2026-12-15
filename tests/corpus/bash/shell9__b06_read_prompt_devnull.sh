#!/bin/bash
read -r -p "Enter name: " name < /dev/null
echo "name=[${name:-none}]"
read -r -p "Other: " other <<< "given"
echo "other=$other"
