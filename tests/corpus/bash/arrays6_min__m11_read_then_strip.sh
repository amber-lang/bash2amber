#!/bin/bash
read -r csv <<< "x,"
csv=${csv%,}
echo "$csv"
